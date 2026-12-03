"""Server-side lookup of imported policy passages through the AlloyDB Auth Proxy."""

from __future__ import annotations

import argparse
import asyncio
import json
import logging
import os
import re
from collections.abc import Awaitable, Callable
from dataclasses import dataclass, field
from pathlib import Path
from typing import Protocol

from dotenv import load_dotenv
from pydantic import ValidationError

from .contracts import PolicyPassage, PolicyRetrievalRequest
from .ports import PolicyRetrievalPort

SEARCHABLE = """
    d.status = 'active' AND (
        d.source_type = 'external_template'
        OR d.source_type = 'company_policy'
        OR d.source_type = 'public'
    )
"""
CORPUS = f"""
    FROM grounding_chunk c JOIN grounding_document d USING (document_id)
    WHERE {SEARCHABLE}
"""
SOURCE_LABELS = {
    "company_policy": "Company policy",
    "external_template": "External policy template",
}
# Lowest similarity that counts as a match, from a 30-question check on these documents.
MIN_RELEVANCE = {"gemini-embedding-2": 0.665}
DEFAULT_MIN_RELEVANCE = 0.57
PASSAGE_FIELDS = """
    c.chunk_id AS passage_id, d.document_id AS source_id, c.body AS text,
    d.title, d.source_type, d.issuer, c.section_ref, d.source_url, d.applicability
"""
TEXT_SEARCH = f"""
    WITH terms AS (
        SELECT to_tsquery('english', string_agg(quote_literal(term), ' | ')) AS query
        FROM unnest(tsvector_to_array(to_tsvector('english', %s))) AS term
    ), priority AS (
        SELECT websearch_to_tsquery('english', %s) AS phrases
    ), passages AS (
        SELECT {PASSAGE_FIELDS},
            setweight(to_tsvector('english', coalesce(c.section_ref, '')), 'A') ||
            setweight(to_tsvector('english', c.body), 'B') AS searchable
        {CORPUS}
    )
    SELECT passage_id, source_id, text, title, source_type, issuer, section_ref, source_url,
        applicability,
        ts_rank(searchable, query, 32) + (searchable @@ phrases)::int AS relevance
    FROM passages CROSS JOIN terms CROSS JOIN priority
    WHERE searchable @@ query
    ORDER BY relevance DESC, passage_id LIMIT 4
"""


HAS_EMBEDDINGS = f"""
    SELECT EXISTS (
        SELECT 1 {CORPUS}
        AND c.embedding_model = %s AND vector_dims(c.embedding) = %s
    ) AS available
"""
# Materialize scores after filtering, so mixed-dimension rows never reach cosine distance.
VECTOR_SEARCH = f"""
    WITH scored AS MATERIALIZED (
        SELECT {PASSAGE_FIELDS}, 1 - (c.embedding <=> %s::vector) AS relevance
        {CORPUS}
        AND c.embedding_model = %s AND vector_dims(c.embedding) = %s
    )
    SELECT * FROM scored WHERE relevance >= %s
    ORDER BY relevance DESC, passage_id LIMIT 4
"""


class PolicyEmbeddings(Protocol):
    model: str
    dimension: int

    def embed(self, text: str, *, task_type: str) -> str: ...


class PolicyUnavailable(Exception):
    """The source lookup could not be completed."""


@dataclass(frozen=True)
class AlloyDBSettings:
    password: str = field(repr=False)
    host: str = "127.0.0.1"
    port: int = 5432
    database: str = "postgres"
    user: str = "postgres"

    @classmethod
    def from_env(cls) -> AlloyDBSettings:
        password = os.getenv("ALLOYDB_PASSWORD")
        if not password:
            raise ValueError("Set ALLOYDB_PASSWORD in the agent environment.")
        return cls(
            password=password,
            host=os.getenv("ALLOYDB_HOST", "127.0.0.1"),
            port=int(os.getenv("ALLOYDB_PORT", "5432")),
            database=os.getenv("ALLOYDB_DATABASE", "postgres"),
            user=os.getenv("ALLOYDB_USER", "postgres"),
        )

    def connect(self, *, read_only: bool = True):
        import psycopg
        from psycopg.rows import dict_row

        options = "-c statement_timeout=3000"
        if read_only:
            options += " -c default_transaction_read_only=on"
        return psycopg.connect(
            host=self.host,
            port=self.port,
            dbname=self.database,
            user=self.user,
            password=self.password,
            connect_timeout=3,
            options=options,
            row_factory=dict_row,
            autocommit=True,
        )


def lexical_query(question: str) -> tuple[str, str]:
    priority = []
    terms = re.sub(
        r"\b(?:about|any|applicable|apply|asking|call|can|does|got|how|installing|"
        r"me|my|please|policy|should|someone|tell|unexpected|what|when|which|who|work)\b",
        " ",
        question,
        flags=re.IGNORECASE,
    )
    if re.search(
        r"\b(?:otp|verification code|one[- ]time (?:password|code))\b", question, re.IGNORECASE
    ):
        terms += " credentials MFA authentication"
        # The templates say credentials and MFA; company policies may use the employee's words.
        priority.extend(
            ('"never share accounts or credentials"', '"MFA prompts"', '"OTP"',
             '"verification code"', '"one time password"')
        )
    if re.search(r"\bremote[- ]access\b", question, re.IGNORECASE):
        terms += " software install untrusted"
        priority.extend(('"software from untrusted sources"', '"remote access"'))
    if re.search(r"\bCERT[- ]In\b", question, re.IGNORECASE) and re.search(
        r"\b(?:apply|applicability|applicable|scope|covered)\b", question, re.IGNORECASE
    ):
        return (
            "applicability covered citizens intermediaries",
            '"individual citizens" OR "directions of 28.04.2022 apply"',
        )
    return terms, " OR ".join(priority)


def passage_from_row(row: dict) -> PolicyPassage:
    row = dict(row)
    issuer = row.pop("issuer", None)
    # Console uploads have no verified address, so they are never called official.
    label = SOURCE_LABELS.get(row["source_type"]) or (
        f"Official {issuer} source"
        if row.get("source_url")
        else f"Public source from {issuer}, added by an administrator"
    )
    return PolicyPassage(
        **row,
        citation=f"{row['title']} — {row['section_ref']} ({label})",
    )


class AlloyDBPolicyRetrieval:
    def __init__(self, settings: AlloyDBSettings, embeddings: PolicyEmbeddings | None = None):
        self.settings = settings
        self.embeddings = embeddings

    async def retrieve(self, request: PolicyRetrievalRequest) -> list[PolicyPassage]:
        try:
            return await asyncio.to_thread(self._retrieve, request.question)
        except Exception as error:
            raise PolicyUnavailable("Policy sources are temporarily unavailable.") from error

    async def severity_rubric(self) -> PolicyPassage | None:
        def lookup():
            with self.settings.connect() as conn:
                row = conn.execute(
                    f"""
                    SELECT {PASSAGE_FIELDS}, 1.0::float AS relevance
                    {CORPUS}
                    AND d.source_type = 'external_template' AND d.title = %s
                    AND c.section_ref = %s
                    ORDER BY c.chunk_id LIMIT 1
                    """,
                    ("incident-management.md", "2. Severity ladder"),
                ).fetchone()
            return passage_from_row(row) if row else None

        try:
            return await asyncio.to_thread(lookup)
        except Exception as error:
            raise PolicyUnavailable("The severity rubric is unavailable.") from error

    def _retrieve(self, question: str) -> list[PolicyPassage]:
        with self.settings.connect() as conn:
            try:
                rows = self._vector_rows(conn, question)
            except PolicyUnavailable:
                rows = conn.execute(TEXT_SEARCH, lexical_query(question)).fetchall()
                if not rows:
                    raise
            else:
                # An empty list is a real "no match". Keyword search would return loose word matches.
                if rows is None:
                    rows = conn.execute(TEXT_SEARCH, lexical_query(question)).fetchall()
        return [passage_from_row(row) for row in rows]

    def _vector_rows(self, conn, question: str) -> list[dict] | None:
        """Return None when there are no embeddings to search."""
        if not self.embeddings:
            return None
        model = self.embeddings.model
        dimension = self.embeddings.dimension
        try:
            if conn.execute(HAS_EMBEDDINGS, (model, dimension)).fetchone()["available"]:
                vector = self.embeddings.embed(question, task_type="RETRIEVAL_QUERY")
                return conn.execute(
                    VECTOR_SEARCH,
                    (vector, model, dimension, MIN_RELEVANCE.get(model, DEFAULT_MIN_RELEVANCE)),
                ).fetchall()
        except Exception as error:
            raise PolicyUnavailable("Semantic policy search is temporarily unavailable.") from error
        return None


def configured_retrieval(*, lexical_only: bool = False) -> AlloyDBPolicyRetrieval:
    settings = AlloyDBSettings.from_env()
    if lexical_only or not (os.getenv("GOOGLE_API_KEY") or os.getenv("GEMINI_API_KEY")):
        return AlloyDBPolicyRetrieval(settings)
    from .policy_embeddings import GeminiPolicyEmbeddings

    return AlloyDBPolicyRetrieval(settings, GeminiPolicyEmbeddings.from_env())


def policy_search_tool(retrieval: PolicyRetrievalPort) -> Callable[[str], Awaitable[dict]]:
    async def search_policy(question: str) -> dict:
        """Find policy passages for a short question with private incident details removed."""
        try:
            request = PolicyRetrievalRequest(question=question.strip())
            passages = await retrieval.retrieve(request)
        except ValidationError:
            return {"ok": False, "status": "invalid_question"}
        except PolicyUnavailable:
            return {"ok": False, "status": "unavailable"}
        return {
            "ok": True,
            "status": "found" if passages else "no_match",
            "passages": [item.model_dump() for item in passages],
        }

    return search_policy


def configured_policy_tool() -> Callable[[str], Awaitable[dict]] | None:
    if os.getenv("RAG_ENABLED", "false").strip().lower() != "true":
        return None
    try:
        return policy_search_tool(configured_retrieval())
    except ValueError:
        logging.getLogger(__name__).warning("Policy retrieval configuration is incomplete.")
        return None


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("question")
    parser.add_argument("--text-only", action="store_true")
    args = parser.parse_args()
    load_dotenv(Path(__file__).resolve().parents[1] / ".env")
    try:
        retrieval = configured_retrieval(lexical_only=args.text_only)
        passages = asyncio.run(retrieval.retrieve(PolicyRetrievalRequest(question=args.question)))
    except (ValueError, PolicyUnavailable):
        parser.exit(1, "Policy retrieval unavailable. Check the AlloyDB configuration and proxy.\n")
    print(json.dumps([item.model_dump() for item in passages], ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
