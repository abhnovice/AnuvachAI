"""Administrator view of the knowledge base, and document uploads into it."""

from __future__ import annotations

import os
import re
import uuid
from datetime import date
from hashlib import sha256
from io import BytesIO
from pathlib import PurePath
from zipfile import ZipFile
from typing import Literal

from .policy_embeddings import MODEL
from .policy_retrieval import SEARCHABLE, AlloyDBSettings

MAX_BYTES = 5 * 1024 * 1024
MAX_SECTIONS = 120
MAX_DOCX_BYTES = 50 * 1024 * 1024  # unpacked size, so a small zip cannot exhaust memory
# gemini-embedding-001 reads at most 2,048 tokens, and Indic text uses more tokens per character.
MAX_SECTION_CHARS = 2000

MIN_PAGE_CHARS = 80  # covers and divider pages carry nothing to cite

Kind = Literal["company_policy", "external_template", "public"]
APPLICABILITY = {
    "company_policy": "Company policy added by an administrator",
    "external_template": "Reference document added by an administrator; not an adopted company policy",
    "public": "Public source added by an administrator; check who each passage applies to",
}
LIST = f"""
    SELECT d.document_id AS id, d.title, d.source_type, d.issuer, d.source_url, d.applicability,
        d.status, d.retrieved_on::text AS added_on, count(c.chunk_id) AS passages,
        count(c.embedding) FILTER (WHERE c.embedding_model = %s) AS indexed, ({SEARCHABLE}) AS searchable
    FROM grounding_document d LEFT JOIN grounding_chunk c USING (document_id)
"""


def embedding_model() -> str:
    return os.getenv("ALLOYDB_EMBEDDING_MODEL", MODEL)


class LibraryError(Exception):
    """A problem the administrator can act on."""

    def __init__(self, status: int, message: str):
        super().__init__(message)
        self.status = status


def library_settings() -> AlloyDBSettings:
    if os.getenv("RAG_ENABLED", "false").strip().lower() != "true":
        raise LibraryError(503, "The knowledge base is not connected.")
    try:
        return AlloyDBSettings.from_env()
    except ValueError:
        raise LibraryError(503, "The knowledge base is not connected.") from None


def split_section(heading: str, body: str) -> list[tuple[str, str]]:
    """Keep each passage small enough to be embedded whole."""
    parts: list[str] = []
    while len(body) > MAX_SECTION_CHARS:
        window = body[:MAX_SECTION_CHARS]
        cut = max(window.rfind("\n\n"), window.rfind("\n"), window.rfind(". ") + 1)
        if cut < MAX_SECTION_CHARS // 2:
            cut = max(window.rfind(" "), MAX_SECTION_CHARS // 2)
        parts.append(body[:cut].strip())
        body = body[cut:].strip()
    parts.append(body)
    parts = [part for part in parts if part]
    if len(parts) == 1:
        return [(heading, parts[0])]
    return [(f"{heading} (part {number})", part) for number, part in enumerate(parts, 1)]


def clean_pdf_text(text: str) -> str:
    """Drop extraction noise: repeated spaces, blank lines and dotted contents lines."""
    lines = (" ".join(line.split()) for line in text.splitlines())
    return "\n".join(line for line in lines if line and not re.search(r"(\. ?){5,}", line))


def word_sections(content: bytes) -> list[tuple[str, str]]:
    from docx import Document
    from docx.table import Table

    try:
        with ZipFile(BytesIO(content)) as archive:
            if sum(item.file_size for item in archive.infolist()) > MAX_DOCX_BYTES:
                raise ValueError("Too large when unpacked")
        blocks = list(Document(BytesIO(content)).iter_inner_content())
    except Exception:  # noqa: BLE001 - python-docx raises many types for damaged files
        raise LibraryError(422, "This Word file could not be read.") from None
    sections: list[tuple[str, str]] = []
    heading, lines = "Introduction", []
    for block in blocks:
        if isinstance(block, Table):
            for row in block.rows:
                # Merged cells repeat in row.cells; keep each text once.
                lines.append(" | ".join(dict.fromkeys(cell.text.strip() for cell in row.cells)))
        elif (block.style and block.style.name or "").startswith(("Heading", "Title")):
            if block.text.strip():
                sections.append((heading, "\n".join(lines)))
                heading, lines = block.text.strip(), []
        else:
            lines.append(block.text)
    return [*sections, (heading, "\n".join(lines))]


def document_sections(
    filename: str,
    content: bytes,
    *,
    pages: tuple[int, int] | None = None,
    max_sections: int = MAX_SECTIONS,
) -> list[tuple[str, str]]:
    suffix = PurePath(filename).suffix.lower()
    sections: list[tuple[str, str]] = []
    if suffix == ".pdf":
        from pypdf import PdfReader

        try:
            for number, page in enumerate(PdfReader(BytesIO(content)).pages, 1):
                if pages and not pages[0] <= number <= pages[1]:
                    continue
                text = clean_pdf_text(page.extract_text() or "")
                if len(text) >= MIN_PAGE_CHARS:
                    sections.append((f"PDF page {number}", text))
        except Exception:  # noqa: BLE001 - pypdf raises many types for damaged files
            raise LibraryError(422, "This PDF could not be read.") from None
    elif suffix == ".docx":
        sections = word_sections(content)
    elif suffix in (".md", ".txt"):
        try:
            text = content.decode("utf-8-sig")
        except UnicodeDecodeError:
            raise LibraryError(422, "Save the file as UTF-8 text and try again.") from None
        heading, lines = "Introduction", []
        for line in text.splitlines():
            match = re.match(r"^#{1,4}\s+(.+?)\s*$", line) if suffix == ".md" else None
            if match:
                sections.append((heading, "\n".join(lines)))
                heading, lines = match.group(1), []
            else:
                lines.append(line)
        sections.append((heading, "\n".join(lines)))
    else:
        raise LibraryError(422, "Upload a PDF, Word (.docx), Markdown or text file.")
    # PostgreSQL text cannot hold NUL, which some PDFs contain.
    passages = [
        passage
        for heading, body in sections
        if (clean := body.replace("\x00", "").strip())
        for passage in split_section(heading.replace("\x00", "")[:200], clean)
    ]
    if not passages:
        raise LibraryError(422, "No readable text was found. Scanned PDFs are not supported.")
    if len(passages) > max_sections:
        raise LibraryError(422, "This document is too long. Split it into smaller files.")
    return passages


def list_documents(settings: AlloyDBSettings) -> list[dict]:
    with settings.connect() as conn:
        return conn.execute(
            f"{LIST} GROUP BY d.document_id ORDER BY d.source_type, d.title",
            (embedding_model(),),
        ).fetchall()


def read_document(settings: AlloyDBSettings, document_id: str) -> dict:
    with settings.connect() as conn:
        document = conn.execute(
            f"{LIST} WHERE d.document_id = %s GROUP BY d.document_id",
            (embedding_model(), document_id),
        ).fetchone()
        if not document:
            raise LibraryError(404, "Document not found.")
        sections = conn.execute(
            """
            SELECT chunk_id AS id, section_ref AS heading, body AS text,
                (embedding IS NOT NULL AND embedding_model = %s) AS indexed
            FROM grounding_chunk WHERE document_id = %s ORDER BY chunk_id
            """,
            (embedding_model(), document_id),
        ).fetchall()
    return {**document, "sections": sections}


def set_document_active(settings: AlloyDBSettings, document_id: str, active: bool) -> dict:
    """Switch a document on or off. Every search and the severity rubric read only active ones."""
    import psycopg

    try:
        with settings.connect(read_only=False) as conn:
            updated = conn.execute(
                "UPDATE grounding_document SET status = %s WHERE document_id = %s",
                ("active" if active else "inactive", document_id),
            ).rowcount
    except psycopg.errors.IntegrityError:
        raise LibraryError(
            409, "The database schema does not accept switching documents off yet."
        ) from None
    if not updated:
        raise LibraryError(404, "Document not found.")
    return read_document(settings, document_id)


def add_document(
    settings: AlloyDBSettings, *, filename: str, content: bytes, kind: Kind, issuer: str,
    active: bool = True,
) -> dict:
    """Store a document and its passages. Embeddings are added by the policy backfill."""
    import psycopg

    if len(content) > MAX_BYTES:
        raise LibraryError(413, "The file is larger than 5 MB.")
    sections = document_sections(filename, content)
    if kind == "company_policy" and any(
        "{{" in heading or "{{" in body for heading, body in sections
    ):
        raise LibraryError(
            422, "This file still has {{blanks}} to fill in. Complete it before adding it as policy."
        )
    document_id = f"upload-{uuid.uuid4()}"
    digest = sha256(content).hexdigest()
    try:
        with settings.connect(read_only=False) as conn, conn.transaction():
            # Titles appear in citations and select the severity rubric, so they must stay unique.
            conn.execute("SELECT pg_advisory_xact_lock(hashtext('anuvach_policy_upload'))")
            if conn.execute(
                "SELECT 1 FROM grounding_document WHERE lower(title) = lower(%s) "
                "OR content_sha256 = %s LIMIT 1",
                (filename, digest),
            ).fetchone():
                raise LibraryError(409, "A document with this name or content already exists.")
            conn.execute(
                """
                INSERT INTO grounding_document (
                    document_id, title, source_type, issuer, source_url, version_label,
                    retrieved_on, applicability, status, content_sha256
                ) VALUES (%s, %s, %s, %s, NULL, 'admin-upload', %s, %s, %s, %s)
                """,
                (
                    document_id, filename, kind, issuer, date.today(), APPLICABILITY[kind],
                    "active" if active else "inactive", digest,
                ),
            )
            with conn.cursor() as cursor:
                cursor.executemany(
                    """
                    INSERT INTO grounding_chunk (
                        chunk_id, document_id, section_ref, body, language_code
                    ) VALUES (%s, %s, %s, %s, 'en')
                    """,
                    [
                        (f"{document_id}-{number:03}", document_id, heading, body)
                        for number, (heading, body) in enumerate(sections, 1)
                    ],
                )
    except psycopg.errors.IntegrityError:
        raise LibraryError(
            409, "The database schema does not accept this type of document yet."
        ) from None
    return read_document(settings, document_id)
