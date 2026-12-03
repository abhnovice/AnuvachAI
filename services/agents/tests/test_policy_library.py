from unittest.mock import MagicMock

import pytest

from anuvach_agents.policy_library import (
    MAX_SECTION_CHARS,
    MAX_SECTIONS,
    LibraryError,
    add_document,
    document_sections,
    library_settings,
)
from anuvach_agents.policy_retrieval import CORPUS, lexical_query, passage_from_row


def test_markdown_is_split_at_headings_and_long_sections_keep_all_text():
    words = " ".join(f"word{number}" for number in range(1500))
    sections = document_sections("policy.md", f"Scope\n# Passwords\n{words}".encode())
    assert sections[0] == ("Introduction", "Scope")
    assert sections[1][0] == "Passwords (part 1)"
    assert all(len(body) <= MAX_SECTION_CHARS for _, body in sections)
    assert " ".join(body for _, body in sections[1:]).split() == words.split()


def test_word_files_keep_headings_and_tables():
    docx = pytest.importorskip("docx")
    from io import BytesIO

    document = docx.Document()
    document.add_heading("Reporting", 1)
    document.add_paragraph("Call the desk.")
    table = document.add_table(rows=1, cols=2)
    table.cell(0, 0).text, table.cell(0, 1).text = "Sev-1", "15 minutes"
    buffer = BytesIO()
    document.save(buffer)
    assert document_sections("policy.DOCX", buffer.getvalue()) == [
        ("Reporting", "Call the desk.\nSev-1 | 15 minutes")
    ]


@pytest.mark.parametrize(
    ("filename", "content"),
    [
        ("policy.docx", b"text"),
        ("policy.xlsx", b"text"),
        ("policy.md", b"  \n"),
        ("policy.txt", b"\xff\xfe\x00"),
        ("policy.pdf", b"not a pdf"),
        ("policy.txt", b"x" * (MAX_SECTION_CHARS * (MAX_SECTIONS + 1))),
    ],
)
def test_unusable_files_are_rejected(filename, content):
    with pytest.raises(LibraryError) as error:
        document_sections(filename, content)
    assert error.value.status == 422


def test_company_policy_with_blanks_never_reaches_the_database():
    pytest.importorskip("psycopg")
    settings = MagicMock()
    with pytest.raises(LibraryError, match="blanks"):
        add_document(
            settings, filename="a.md", content=b"Call {{phone}}", kind="company_policy", issuer="IT"
        )
    settings.connect.assert_not_called()


def test_company_policy_is_searched_and_labelled():
    assert "d.source_type = 'company_policy'" in CORPUS
    passage = passage_from_row({
        "passage_id": "1", "source_id": "1", "text": "Report to IT.", "title": "IT policy.pdf",
        "source_type": "company_policy", "section_ref": "PDF page 1", "source_url": None,
        "applicability": "All staff", "relevance": 0.9,
    })
    assert passage.citation == "IT policy.pdf — PDF page 1 (Company policy)"


def test_keyword_fallback_also_prioritises_the_employees_own_words():
    assert '"OTP"' in lexical_query("A caller wants my OTP")[1]
    assert '"remote access"' in lexical_query("Install a remote-access app?")[1]


def test_library_needs_rag_enabled(monkeypatch):
    monkeypatch.setenv("RAG_ENABLED", "false")
    with pytest.raises(LibraryError) as error:
        library_settings()
    assert error.value.status == 503
