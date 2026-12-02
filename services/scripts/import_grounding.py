from datetime import date
from getpass import getpass
from hashlib import sha256
from pathlib import Path
import re

import psycopg
from pypdf import PdfReader


# Script: AnuvachAI/services/scripts/import_grounding.py
# parents[2] is the AnuvachAI repository root.
ROOT = Path(__file__).resolve().parents[2]
SOURCES = ROOT / "docs" / "Grounding_Sources"

POLICY_FILES = [
    "acceptable-use.md",
    "access-control.md",
    "change-management.md",
    "data-classification.md",
    "incident-management.md",
]

CERT_FAQ_URL = (
    "https://www.cert-in.org.in/PDF/"
    "FAQs_on_CyberSecurityDirections_May2022.pdf"
)


def markdown_sections(text: str) -> list[tuple[str, str]]:
    sections = []
    heading = "Introduction"
    lines = []

    for line in text.splitlines():
        match = re.match(r"^#{1,4}\s+(.+?)\s*$", line)

        if match:
            body = "\n".join(lines).strip()
            if body:
                sections.append((heading, body))

            heading = match.group(1).strip()
            lines = []
        else:
            lines.append(line)

    body = "\n".join(lines).strip()
    if body:
        sections.append((heading, body))

    return sections


def pdf_sections(path: Path) -> list[tuple[str, str]]:
    sections = []

    for page_number, page in enumerate(PdfReader(path).pages, start=1):
        text = (page.extract_text() or "").strip()
        if text:
            sections.append((f"PDF page {page_number}", text))

    return sections


def import_file(
    conn: psycopg.Connection,
    path: Path,
    source_type: str,
    issuer: str,
    source_url: str,
    applicability: str,
) -> None:
    raw = path.read_bytes()
    file_hash = sha256(raw).hexdigest()
    document_id = path.stem

    sections = (
        pdf_sections(path)
        if path.suffix.lower() == ".pdf"
        else markdown_sections(raw.decode("utf-8"))
    )

    if not sections:
        raise ValueError(f"No readable text found in {path}")

    # If the file has not changed, keep existing chunks and future embeddings.
    previous = conn.execute(
        "SELECT content_sha256 FROM grounding_document WHERE document_id = %s",
        (document_id,),
    ).fetchone()

    if previous and previous[0] == file_hash:
        print(f"Unchanged: {path.name}")
        return

    with conn.transaction():
        conn.execute(
            """
            INSERT INTO grounding_document (
                document_id, title, source_type, issuer, source_url,
                version_label, retrieved_on, applicability, status,
                content_sha256
            )
            VALUES (
                %s, %s, %s, %s, %s,
                %s, %s, %s, 'active',
                %s
            )
            ON CONFLICT (document_id) DO UPDATE SET
                title = EXCLUDED.title,
                source_type = EXCLUDED.source_type,
                issuer = EXCLUDED.issuer,
                source_url = EXCLUDED.source_url,
                version_label = EXCLUDED.version_label,
                retrieved_on = EXCLUDED.retrieved_on,
                applicability = EXCLUDED.applicability,
                status = EXCLUDED.status,
                content_sha256 = EXCLUDED.content_sha256
            """,
            (
                document_id,
                path.name,
                source_type,
                issuer,
                source_url,
                "source-file-v1",
                date.today(),
                applicability,
                file_hash,
            ),
        )

        # Replace chunks only when the source file has changed.
        conn.execute(
            "DELETE FROM grounding_chunk WHERE document_id = %s",
            (document_id,),
        )

        for number, (heading, body) in enumerate(sections, start=1):
            conn.execute(
                """
                INSERT INTO grounding_chunk (
                    chunk_id, document_id, section_ref, body,
                    language_code
                )
                VALUES (%s, %s, %s, %s, 'en')
                """,
                (
                    f"{document_id}-{number:03}",
                    document_id,
                    heading,
                    body,
                ),
            )

    print(f"Imported: {path.name} ({len(sections)} sections)")


def main() -> None:
    if not SOURCES.is_dir():
        raise SystemExit(f"Grounding folder not found: {SOURCES}")

    missing = [
        name for name in POLICY_FILES
        if not (SOURCES / name).is_file()
    ]
    if missing:
        raise SystemExit(
            f"Files missing from {SOURCES}: {', '.join(missing)}"
        )

    faq_files = sorted(
        path for path in SOURCES.glob("*.pdf")
        if "FAQ" in path.name.upper()
    )

    print(f"Reading files from: {SOURCES}")
    print(f"CERT-In FAQ PDFs found: {len(faq_files)}")

    password = getpass("AlloyDB postgres password: ")

    with psycopg.connect(
        host="127.0.0.1",
        port=5432,
        dbname="postgres",
        user="postgres",
        password=password,
    ) as conn:
        for name in POLICY_FILES:
            import_file(
                conn=conn,
                path=SOURCES / name,
                source_type="external_template",
                issuer="Inblade security-policy-pack",
                source_url=(
                    "https://github.com/Inblade/"
                    f"security-policy-pack/blob/main/policies/{name}"
                ),
                applicability=(
                    "External MIT-licensed reference template; "
                    "not an adopted company policy"
                ),
            )

        for path in faq_files:
            import_file(
                conn=conn,
                path=path,
                source_type="public",
                issuer="CERT-In",
                source_url=CERT_FAQ_URL,
                applicability=(
                    "CERT-In Directions FAQ; check the applicability "
                    "of each answer before using it"
                ),
            )

    print("Import complete.")


if __name__ == "__main__":
    main()