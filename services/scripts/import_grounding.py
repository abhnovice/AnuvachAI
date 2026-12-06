from datetime import date
from getpass import getpass
from hashlib import sha256
import json
import os
from pathlib import Path
import sys

import psycopg
from psycopg import sql


# Script: AnuvachAI/services/scripts/import_grounding.py
# parents[2] is the AnuvachAI repository root.
ROOT = Path(__file__).resolve().parents[2]
SOURCES = ROOT / "docs" / "Grounding_Sources"
PUBLIC = SOURCES / "public"
COMPANY = SOURCES / "company"
# Raise this when passage splitting changes, so unchanged files are split again.
VERSION = "source-file-v2"

sys.path.insert(0, str(ROOT / "services" / "agents"))
from anuvach_agents.policy_library import document_sections  # noqa: E402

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


SOURCE_TYPES = ("company_policy", "external_template", "public")


def allow_source_types(conn: psycopg.Connection) -> None:
    """Older databases accept only some document types. Allow all three, keeping any in use."""
    row = conn.execute(
        "SELECT pg_get_constraintdef(oid) FROM pg_constraint "
        "WHERE conname = 'grounding_document_source_type_check'"
    ).fetchone()
    if row and all(f"'{kind}'" in row[0] for kind in SOURCE_TYPES):
        return
    used = {
        kind
        for (kind,) in conn.execute("SELECT DISTINCT source_type FROM grounding_document")
        if kind
    }
    allowed = sorted(used | set(SOURCE_TYPES))
    with conn.transaction():
        conn.execute(
            "ALTER TABLE grounding_document "
            "DROP CONSTRAINT IF EXISTS grounding_document_source_type_check"
        )
        conn.execute(
            sql.SQL(
                "ALTER TABLE grounding_document ADD CONSTRAINT "
                "grounding_document_source_type_check CHECK (source_type IN ({}))"
            ).format(sql.SQL(", ").join(sql.Literal(kind) for kind in allowed))
        )
    print(f"Document types allowed: {', '.join(allowed)}")


def import_file(conn: psycopg.Connection, path: Path, **details) -> None:
    """Import one file. A failure is reported and skipped so the other files still load."""
    try:
        _import_file(conn, path, **details)
    except (psycopg.Error, ValueError) as error:
        detail = str(error).splitlines()[0] if str(error) else ""
        print(f"Skipped {path.name}: {type(error).__name__} {detail}")


def _import_file(
    conn: psycopg.Connection,
    path: Path,
    source_type: str,
    issuer: str,
    source_url: str | None,
    applicability: str,
    pages: tuple[int, int] | None = None,
) -> None:
    raw = path.read_bytes()
    file_hash = sha256(raw).hexdigest()
    document_id = path.stem

    # If the file has not changed, keep existing chunks and future embeddings.
    previous = conn.execute(
        "SELECT content_sha256, version_label FROM grounding_document WHERE document_id = %s",
        (document_id,),
    ).fetchone()

    # A server restart skips documents it already has. Edited text files, such as the
    # company SOPs, are cheap to compare, so their changes still reach the database.
    # The console's on/off status is kept either way.
    if previous and "--new-only" in sys.argv and (
        path.suffix.lower() not in {".md", ".txt"}
        or tuple(previous) == (file_hash, VERSION)
    ):
        print(f"Already there: {path.name}")
        return

    # Curated files may be longer than the limit for uploads from the admin page.
    sections = document_sections(path.name, raw, pages=pages, max_sections=1000)

    if not sections:
        raise ValueError(f"No readable text found in {path}")

    if previous and tuple(previous) == (file_hash, VERSION):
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
                content_sha256 = EXCLUDED.content_sha256
            """,
            (
                document_id,
                path.name,
                source_type,
                issuer,
                source_url,
                VERSION,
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

    password = os.getenv("ALLOYDB_PASSWORD") or getpass("AlloyDB postgres password: ")

    with psycopg.connect(
        host="127.0.0.1",
        port=int(os.getenv("ALLOYDB_PORT", "5432")),
        dbname="postgres",
        user="postgres",
        password=password,
    ) as conn:
        allow_source_types(conn)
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

        for path in sorted(COMPANY.glob("*.md")):
            import_file(
                conn=conn,
                path=path,
                source_type="company_policy",
                issuer="Meridian",
                source_url=None,
                applicability="Sample company policy for the Meridian demo organisation",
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

        for item in json.loads((PUBLIC / "sources.json").read_text("utf-8")):
            if not (PUBLIC / item["file"]).is_file():
                print(f"Missing: {item['file']}. Download it from {item['url']}")
                continue
            import_file(
                conn=conn,
                path=PUBLIC / item["file"],
                source_type="public",
                issuer=item["issuer"],
                source_url=item["url"],
                applicability=item["applicability"],
                pages=tuple(item["pages"]) if "pages" in item else None,
            )

    print("Import complete.")


if __name__ == "__main__":
    main()
