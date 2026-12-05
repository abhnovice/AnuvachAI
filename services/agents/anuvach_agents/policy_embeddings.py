"""Gemini retrieval embeddings, and the AlloyDB backfill for missing or outdated ones."""

from __future__ import annotations

import math
import os
import time
from concurrent.futures import ThreadPoolExecutor
from dataclasses import dataclass

from .policy_retrieval import CORPUS, AlloyDBSettings, PolicyUnavailable

MODEL = "gemini-embedding-2"
DIMENSION = 768


@dataclass(frozen=True)
class GeminiPolicyEmbeddings:
    model: str = MODEL
    dimension: int = DIMENSION

    @classmethod
    def from_env(cls) -> GeminiPolicyEmbeddings:
        dimension = int(os.getenv("ALLOYDB_EMBEDDING_DIMENSION", str(DIMENSION)))
        if dimension < 1:
            raise ValueError("ALLOYDB_EMBEDDING_DIMENSION must be positive.")
        return cls(os.getenv("ALLOYDB_EMBEDDING_MODEL", MODEL), dimension)

    def embed(self, text: str, *, task_type: str, title: str = "none") -> str:
        from google import genai
        from google.genai import types

        if self.model == "gemini-embedding-2":
            # This model takes the task in the text and rejects task_type.
            contents = (
                f"title: {title} | text: {text}"
                if task_type == "RETRIEVAL_DOCUMENT"
                else f"task: search result | query: {text}"
            )
            config_task = None
        else:
            contents = text if title == "none" else f"{title}\n{text}"
            config_task = task_type
        # On Google Cloud this model is served only from the global endpoint.
        cloud = os.getenv("GOOGLE_GENAI_USE_VERTEXAI", "").lower() in ("1", "true")
        with genai.Client(
            **({"location": "global"} if cloud else {}),
            http_options=types.HttpOptions(
                timeout=4000,
                retry_options=types.HttpRetryOptions(attempts=1),
            )
        ) as client:
            result = client.models.embed_content(
                model=self.model,
                contents=contents,
                config=types.EmbedContentConfig(
                    task_type=config_task,
                    output_dimensionality=self.dimension,
                ),
            )
        values = (result.embeddings or [None])[0]
        vector = values.values if values else None
        if (
            vector is None
            or len(vector) != self.dimension
            or not all(math.isfinite(value) for value in vector)
            or not any(vector)
        ):
            raise ValueError("Gemini returned an invalid embedding.")
        return "[" + ",".join(map(str, vector)) + "]"


# Admin uploads index within one web request, which Firebase Hosting ends after 60 seconds.
PARALLEL_EMBEDDINGS = 8
# Waits after Gemini answers 429 (too many requests) before trying a passage again.
RATE_LIMIT_WAITS = (5, 15, 30, 60)


def _embed_patiently(embeddings: GeminiPolicyEmbeddings, wait=time.sleep, **request) -> str:
    """Embed one passage, waiting and retrying while Gemini says there are too many requests."""
    for delay in (*RATE_LIMIT_WAITS, None):
        try:
            return embeddings.embed(**request)
        except Exception as error:  # noqa: BLE001 - only rate limits are retried
            if getattr(error, "code", None) != 429 or delay is None:
                raise
            wait(delay)
    raise AssertionError("unreachable")


def backfill(
    settings: AlloyDBSettings,
    embeddings: GeminiPolicyEmbeddings,
    parallel: int = PARALLEL_EMBEDDINGS,
    patient: bool = False,
) -> tuple[int, int]:
    """Embed passages that have none. patient=True retries rate-limited passages (for scripts)."""
    embedded = failed = 0
    embed = (
        (lambda text, **request: _embed_patiently(embeddings, text=text, **request))
        if patient
        else embeddings.embed
    )
    with (
        ThreadPoolExecutor(parallel) as pool,
        settings.connect(read_only=False) as conn,
    ):
        # A session lock serializes CLI runs without holding a transaction during API calls.
        lock = conn.execute(
            "SELECT pg_try_advisory_lock(hashtext('anuvach_policy_backfill')) AS acquired"
        ).fetchone()
        if not lock["acquired"]:
            raise PolicyUnavailable("Another backfill is already running.")
        column = conn.execute("""
            SELECT format_type(atttypid, atttypmod) AS type
            FROM pg_attribute
            WHERE attrelid = 'grounding_chunk'::regclass AND attname = 'embedding'
            """).fetchone()
        if not column or column["type"] not in ("vector", f"vector({embeddings.dimension})"):
            raise ValueError("Embedding dimension must match grounding_chunk.embedding.")
        rows = conn.execute(f"""
            SELECT c.chunk_id, c.body, c.section_ref, d.title, d.content_sha256
            {CORPUS} AND (c.embedding IS NULL OR c.embedding_model IS DISTINCT FROM %s)
            ORDER BY c.chunk_id
            """, (embeddings.model,)).fetchall()
        pending = [
            pool.submit(
                embed,
                row["body"],
                task_type="RETRIEVAL_DOCUMENT",
                title=f"{row['title']} - {row['section_ref']}",
            )
            for row in rows
        ]
        for row, result in zip(rows, pending, strict=True):
            try:
                vector = result.result()
                updated = conn.execute(
                    f"""
                    UPDATE grounding_chunk SET embedding = %s::vector, embedding_model = %s
                    WHERE chunk_id = (
                        SELECT c.chunk_id {CORPUS}
                        AND c.chunk_id = %s AND d.content_sha256 IS NOT DISTINCT FROM %s AND c.body = %s
                    )
                    """,
                    (vector, embeddings.model, row["chunk_id"], row["content_sha256"], row["body"]),
                ).rowcount
                embedded += updated
                failed += 1 - updated
            except Exception as error:  # noqa: BLE001 - isolate individual chunk failures
                code = getattr(error, "code", None)
                print(
                    f"Chunk {row['chunk_id']} failed ({type(error).__name__}"
                    f"{f' {code}' if code else ''})."
                )
                failed += 1
    return embedded, failed


def main() -> None:
    from argparse import ArgumentParser
    from pathlib import Path

    from dotenv import load_dotenv

    parser = ArgumentParser(description=__doc__)
    parser.parse_args()
    load_dotenv(Path(__file__).resolve().parents[1] / ".env")
    if not (os.getenv("GOOGLE_API_KEY") or os.getenv("GEMINI_API_KEY")):
        parser.exit(1, "Set GOOGLE_API_KEY or GEMINI_API_KEY in the agent environment.\n")
    try:
        # The command line runs in the background, so it goes slowly and waits out rate limits.
        embedded, failed = backfill(
            AlloyDBSettings.from_env(),
            GeminiPolicyEmbeddings.from_env(),
            parallel=int(os.getenv("POLICY_BACKFILL_PARALLEL", "2")),
            patient=True,
        )
    except (PolicyUnavailable, ValueError) as error:
        parser.exit(1, f"{error}\n")
    except Exception as error:  # noqa: BLE001 - keep provider details private
        parser.exit(
            1, f"Backfill unavailable ({type(error).__name__}). Check the proxy and schema.\n"
        )
    print(f"Embedded: {embedded}. Failed: {failed}.")
    if failed:
        parser.exit(1)


if __name__ == "__main__":
    main()
