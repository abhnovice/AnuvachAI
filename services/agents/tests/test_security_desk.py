import asyncio
import json
from datetime import UTC, datetime
from types import SimpleNamespace

import pytest

from security_desk.agent import build_security_desk
from security_desk.incidents import incident_tools
from security_desk.knowledge import knowledge_tools
from security_desk.policies import search_policy

NOW = datetime(2026, 12, 3, 12, tzinfo=UTC)
ANALYST = SimpleNamespace(user_id="Analyst@example.com")


def report(number, created, status="submitted", suggested=None, reviewed=None):
    item = {
        "id": f"ANV-{number}",
        "createdAt": created,
        "status": status,
        "assignment": None,
        "facts": {
            "employeeId": "private-employee",
            "description": f"Sample report {number}",
            "incidentType": "support_call",
            "reporting": {"transcript": [{"speaker": "employee", "text": "private-transcript"}]},
        },
    }
    if suggested:
        item["triage"] = {
            "status": "completed",
            "result": {
                "proposal": {
                    "incident_type": "voice_phishing",
                    "proposed_severity": suggested,
                    "severity_explanation": {"text": "Reason", "fact_ids": ["F001"]},
                }
            },
        }
    if reviewed:
        item["reviewedSeverity"] = reviewed
    return item


class FakeSource:
    def __init__(self):
        self.reports = [
            report(1, "2026-12-03T10:00:00.000Z", suggested="low"),
            report(2, "2026-12-02T10:00:00.000Z", suggested="high"),
            report(3, "2026-12-01T10:00:00.000Z", suggested="low", reviewed="critical"),
            report(4, "2026-12-01T09:00:00.000Z", status="closed", suggested="critical"),
            report(5, "2026-10-20T10:00:00.000Z"),
        ]

    def since(self, created_after):
        return [item for item in self.reports if item["createdAt"] >= created_after]

    def get(self, incident_id):
        return next((item for item in self.reports if item["id"] == incident_id), None)


@pytest.fixture
def tools(monkeypatch):
    monkeypatch.setenv("SECURITY_DESK_ALLOWED_USERS", "analyst@example.com, other@example.com")
    return {tool.__name__: tool for tool in incident_tools(FakeSource(), lambda: NOW)}


def test_queue_is_prioritized_and_human_review_wins(tools):
    result = asyncio.run(tools["list_incidents"](ANALYST))
    assert [item["id"] for item in result["incidents"]] == ["ANV-3", "ANV-2", "ANV-5", "ANV-1"]
    assert result["incidents"][0]["severity_source"] == "reviewed"
    assert result["incidents"][1]["severity_source"] == "suggested"
    high = asyncio.run(tools["list_incidents"](ANALYST, severity="high"))
    assert [item["id"] for item in high["incidents"]] == ["ANV-2"]
    assert asyncio.run(tools["list_incidents"](ANALYST, status="bad"))["status"] == "invalid_filter"


def test_detail_omits_identity_and_transcript(tools):
    result = asyncio.run(tools["get_incident"]("ANV-2", ANALYST))
    assert result["category"] == "voice_phishing"
    assert "private" not in json.dumps(result)
    assert asyncio.run(tools["get_incident"]("ANV-9", ANALYST))["status"] == "not_found"
    assert asyncio.run(tools["get_incident"]("ANV-1/x", ANALYST))["status"] == "invalid_id"


def test_trends_compare_periods_and_clock_counts_down(tools):
    trends = asyncio.run(tools["incident_trends"](ANALYST, days=30))
    assert (trends["total"], trends["previous_total"]) == (4, 1)
    assert asyncio.run(tools["reporting_clock"]("ANV-1", ANALYST))["hours_remaining"] == 4.0
    assert asyncio.run(tools["reporting_clock"]("ANV-2", ANALYST))["hours_remaining"] == -20.0


@pytest.mark.parametrize("allowed", ["", "someone@example.com"])
def test_every_incident_tool_fails_closed(tools, monkeypatch, allowed):
    monkeypatch.setenv("SECURITY_DESK_ALLOWED_USERS", allowed)
    for context in (ANALYST, SimpleNamespace(user_id="")):
        for name, args in {
            "list_incidents": (context,),
            "get_incident": ("ANV-1", context),
            "incident_trends": (context,),
            "reporting_clock": ("ANV-1", context),
        }.items():
            result = asyncio.run(tools[name](*args))
            assert result == {"ok": False, "status": "access_denied"}


def test_storage_failure_hides_provider_details(monkeypatch):
    monkeypatch.setenv("SECURITY_DESK_ALLOWED_USERS", "analyst@example.com")

    class Broken(FakeSource):
        def since(self, created_after):
            raise RuntimeError("secret provider detail")

    result = asyncio.run(incident_tools(Broken())[0](ANALYST))
    assert result == {"ok": False, "status": "unavailable"}


def test_policy_search_cites_matching_section():
    result = search_policy("What is the severity ladder?")
    assert result["passages"][0]["citation"] == (
        "incident-management.md — 2. Severity ladder (External policy template)"
    )
    assert search_policy("zzzqqq")["status"] == "no_match"


def test_agent_builds_and_declares_every_tool():
    from google.adk.tools.function_tool import FunctionTool

    agent = build_security_desk(FakeSource())
    declarations = {
        tool.__name__: FunctionTool(tool)._get_declaration().model_dump_json()
        for tool in agent.tools
    }
    assert set(declarations) == {
        "list_incidents", "get_incident", "incident_trends", "reporting_clock", "search_policy",
        "list_knowledge_documents",
    }
    assert all("tool_context" not in text for text in declarations.values())


def test_knowledge_tools_use_the_backend_and_fail_closed(monkeypatch):
    monkeypatch.setenv("SECURITY_DESK_ALLOWED_USERS", "analyst@example.com")
    calls = []

    def backend(method, path, body=None):
        calls.append((method, path, body))
        if body and body["question"] == "broken":
            raise RuntimeError("secret provider detail")
        if method == "GET":
            return {"documents": [{"id": "private-id", "title": "IT policy.md"}]}
        return {"ok": True, "status": "found", "passages": []}

    search, documents = knowledge_tools(backend)
    monkeypatch.delenv("KNOWLEDGE_URL", raising=False)
    assert asyncio.run(search("severity ladder", ANALYST))["status"] == "found"
    assert asyncio.run(documents(ANALYST))["status"] == "not_connected"
    assert calls == []

    monkeypatch.setenv("KNOWLEDGE_URL", "https://backend.example")
    assert asyncio.run(search("otp", ANALYST))["status"] == "found"
    assert calls == [("POST", "/service/v1/knowledge/search", {"question": "otp"})]
    listed = asyncio.run(documents(ANALYST))
    assert listed["documents"][0]["title"] == "IT policy.md"
    assert "private-id" not in json.dumps(listed)
    # A failed live lookup must not fall back to templates that may be switched off.
    assert asyncio.run(search("broken", ANALYST)) == {"ok": False, "status": "unavailable"}
    stranger = SimpleNamespace(user_id="stranger@example.com")
    assert asyncio.run(search("otp", stranger))["status"] == "access_denied"
    assert asyncio.run(documents(stranger))["status"] == "access_denied"
