import asyncio
from unittest.mock import MagicMock, Mock

import pytest

from anuvach_agents.policy_embeddings import GeminiPolicyEmbeddings, backfill
from anuvach_agents.policy_retrieval import (
    CORPUS,
    HAS_EMBEDDINGS,
    TEXT_SEARCH,
    VECTOR_SEARCH,
    AlloyDBPolicyRetrieval,
    configured_policy_tool,
    passage_from_row,
    policy_search_tool,
)
from anuvach_agents.reporting_agent import build_reporting_agent


@pytest.fixture
def settings_and_db():
    settings = MagicMock()
    db = settings.connect.return_value.__enter__.return_value
    return settings, db


def template():
    return {
        "passage_id": "acceptable-use-001",
        "source_id": "acceptable-use",
        "text": "Never share accounts or credentials.",
        "title": "acceptable-use.md",
        "source_type": "external_template",
        "section_ref": "2. Accounts and identity",
        "source_url": "https://example.com/acceptable-use.md",
        "applicability": "External reference template",
        "relevance": 0.9,
    }


def test_text_retrieval_filters_and_cites_both_source_types(settings_and_db):
    settings, db = settings_and_db
    db.execute.return_value.fetchall.return_value = [
        template(),
        {
            **template(),
            "passage_id": "faq-005",
            "source_id": "faq",
            "title": "faq.pdf",
            "source_type": "public",
            "issuer": "CERT-In",
            "section_ref": "PDF page 8",
        },
    ]
    search = policy_search_tool(AlloyDBPolicyRetrieval(settings))
    result = asyncio.run(search("Unexpected support call asking for an OTP"))
    assert result["status"] == "found"
    template_passage, pdf_passage = result["passages"]
    assert template_passage["citation"] == (
        "acceptable-use.md — 2. Accounts and identity (External policy template)"
    )
    assert pdf_passage["citation"] == "faq.pdf — PDF page 8 (Official CERT-In source)"
    sql, params = db.execute.call_args.args
    assert sql == TEXT_SEARCH
    assert "d.status = 'active'" in sql
    assert "d.source_type = 'external_template'" in sql
    assert "d.source_type = 'public'" in sql
    assert "credentials MFA" in params[0]


def test_empty_match_and_database_failure_are_distinct(settings_and_db):
    settings, db = settings_and_db
    db.execute.return_value.fetchall.return_value = []
    search = policy_search_tool(AlloyDBPolicyRetrieval(settings))
    assert asyncio.run(search("Cafeteria menu")) == {
        "ok": True,
        "status": "no_match",
        "passages": [],
    }
    settings.connect.side_effect = OSError("connection failed")
    assert asyncio.run(search("Query")) == {"ok": False, "status": "unavailable"}


def test_vector_search_and_embedding_failure_fallback(settings_and_db):
    settings, db = settings_and_db
    embeddings = Mock(model="gemini-embedding-001", dimension=768)
    embeddings.embed.return_value = "[0.5,0.5]"
    db.execute.return_value.fetchone.return_value = {"available": True}
    db.execute.return_value.fetchall.return_value = [template()]
    search = policy_search_tool(AlloyDBPolicyRetrieval(settings, embeddings))
    assert asyncio.run(search("OTP"))["status"] == "found"
    embeddings.embed.assert_called_once_with("OTP", task_type="RETRIEVAL_QUERY")
    assert db.execute.call_args_list[0].args == (HAS_EMBEDDINGS, (embeddings.model, 768))
    assert db.execute.call_args.args == (VECTOR_SEARCH, ("[0.5,0.5]", embeddings.model, 768, 0.57))
    assert CORPUS in VECTOR_SEARCH
    db.execute.return_value.fetchall.return_value = []
    assert asyncio.run(search("Cafeteria menu"))["status"] == "no_match"
    assert db.execute.call_args.args[0] == VECTOR_SEARCH
    db.execute.return_value.fetchall.return_value = [template()]
    embeddings.embed.side_effect = TimeoutError
    assert asyncio.run(search("OTP"))["status"] == "found"
    assert db.execute.call_args.args[0] == TEXT_SEARCH
    db.execute.return_value.fetchall.return_value = []
    assert asyncio.run(search("Cafeteria menu")) == {"ok": False, "status": "unavailable"}


def test_policy_tool_is_opt_in_for_both_text_and_voice(monkeypatch):
    monkeypatch.setenv("RAG_ENABLED", "false")
    monkeypatch.setenv("ALLOYDB_PASSWORD", "test")
    assert configured_policy_tool() is None
    disabled = build_reporting_agent()
    assert not disabled.tools
    assert "policy answers are unavailable" in disabled.instruction

    monkeypatch.setenv("RAG_ENABLED", "true")
    tool = configured_policy_tool()
    assert tool is not None
    text = build_reporting_agent(policy_tool=tool)
    assert text.tools == [tool]
    assert "exact supplied citation" in text.instruction
    voice = build_reporting_agent(spoken_language="English", policy_tool=tool)
    assert voice.tools == [tool]
    assert "Wait for the search result before speaking" in voice.instruction
    disabled_voice = build_reporting_agent(spoken_language="English")
    assert not disabled_voice.tools
    assert "cannot answer company-policy questions" in disabled_voice.instruction


def test_rejects_wrong_embedding_dimension(monkeypatch):
    from google import genai

    client = Mock()
    client.__enter__ = Mock(return_value=client)
    client.__exit__ = Mock()
    client.models.embed_content.return_value = Mock(embeddings=[Mock(values=[1.0])])
    monkeypatch.setattr(genai, "Client", Mock(return_value=client))
    with pytest.raises(ValueError, match="invalid embedding"):
        GeminiPolicyEmbeddings().embed("OTP", task_type="RETRIEVAL_QUERY")


def test_backfill_writes_missing_or_outdated_chunks_and_records_failures(settings_and_db):
    settings, db = settings_and_db
    db.execute.return_value.fetchone.side_effect = [{"acquired": True}, {"type": "vector"}]
    row = {
        "chunk_id": "chunk-1",
        "title": "template.md",
        "section_ref": "Software",
        "body": "Example text",
        "content_sha256": "hash",
    }
    db.execute.return_value.fetchall.return_value = [
        row, {**row, "chunk_id": "chunk-2", "body": "Unreadable"}
    ]
    db.execute.return_value.rowcount = 1
    embeddings = Mock(model="gemini-embedding-001", dimension=768)

    def embed(text, *, task_type, title):
        if "Unreadable" in text:
            raise TimeoutError
        return "[0.5,0.5]"

    embeddings.embed.side_effect = embed
    assert backfill(settings, embeddings) == (1, 1)
    selection, update = db.execute.call_args_list[-2:]
    assert "c.embedding IS NULL" in selection.args[0]
    assert "c.embedding_model IS DISTINCT FROM %s" in selection.args[0]
    assert selection.args[1] == (embeddings.model,)
    assert update.args[1] == ("[0.5,0.5]", embeddings.model, "chunk-1", "hash", "Example text")
    assert embeddings.embed.call_args.kwargs == {
        "task_type": "RETRIEVAL_DOCUMENT", "title": "template.md - Software"
    }


def test_uploaded_public_source_is_not_called_official():
    row = {
        "passage_id": "upload-1-001",
        "source_id": "upload-1",
        "text": "Do not share your OTP.",
        "title": "booklet.pdf",
        "source_type": "public",
        "issuer": "Example Regulator",
        "section_ref": "Page 1",
        "applicability": "Check who it applies to",
        "relevance": 0.9,
    }
    uploaded = passage_from_row({**row, "source_url": None})
    verified = passage_from_row({**row, "source_url": "https://example.org/booklet.pdf"})
    assert "Official" not in uploaded.citation
    assert "Official Example Regulator source" in verified.citation


def test_patient_embedding_waits_out_rate_limits_only():
    from anuvach_agents.policy_embeddings import _embed_patiently

    class RateLimited(Exception):
        code = 429

    embeddings = Mock()
    embeddings.embed.side_effect = [RateLimited(), RateLimited(), "[0.5]"]
    waits = []
    assert _embed_patiently(embeddings, wait=waits.append, text="OTP", task_type="X") == "[0.5]"
    assert waits == [5, 15]

    embeddings.embed.side_effect = TimeoutError
    with pytest.raises(TimeoutError):
        _embed_patiently(embeddings, wait=waits.append, text="OTP", task_type="X")
    assert waits == [5, 15]

    embeddings.embed.side_effect = RateLimited()
    with pytest.raises(RateLimited):
        _embed_patiently(embeddings, wait=waits.append, text="OTP", task_type="X")
    assert waits == [5, 15, 5, 15, 30, 60]
