import pytest
from fastapi import FastAPI, WebSocketDisconnect
from fastapi.testclient import TestClient

from anuvach_agents.contracts import Language
from anuvach_agents.desk_live import DESK_LIVE_USER, build_desk_live_agent, register_desk_live


async def search_policy(question: str) -> dict:
    return {"ok": True}


def list_incidents() -> dict:
    return {"ok": True}


def test_voice_desk_uses_gemini_live_with_desk_tools_and_rules(monkeypatch):
    monkeypatch.delenv("SECURITY_DESK_LIVE_MODEL", raising=False)
    monkeypatch.delenv("REPORTING_LIVE_MODEL", raising=False)
    agent = build_desk_live_agent(Language.HINDI, search_policy, tools=[list_incidents])
    assert agent.model == "gemini-3.8-live"
    assert [tool.__name__ for tool in agent.tools] == ["list_incidents", "search_policy"]
    assert "read-only" in agent.instruction
    assert "Reply in Hindi" in agent.instruction
    assert DESK_LIVE_USER == "anuvach-console"


def test_voice_desk_default_tools_are_the_read_only_incident_tools():
    agent = build_desk_live_agent(Language.ENGLISH, None)
    assert {tool.__name__ for tool in agent.tools} == {
        "list_incidents", "get_incident", "incident_trends", "reporting_clock",
    }


def test_voice_desk_rejects_cross_origin_unknown_language_and_missing_key():
    app = FastAPI()
    app.state.errors = []
    register_desk_live(app, None, lambda: False, agent_factory=lambda *_: None)
    client = TestClient(app)
    for url, headers, code in [
        ("/api/desk/live?language=xx", {}, 4400),
        ("/api/desk/live", {"origin": "https://elsewhere.example"}, 4403),
    ]:
        with pytest.raises(WebSocketDisconnect) as closed:
            with client.websocket_connect(url, headers=headers):
                pass
        assert closed.value.code == code
    with client.websocket_connect("/api/desk/live?language=en") as socket:
        assert socket.receive_json() == {"type": "error", "message": "Voice is not configured."}


def test_agent_instructions_have_no_template_braces():
    # ADK treats {name} in an instruction as a session variable and fails the turn.
    from anuvach_agents.reporting_agent import build_reporting_agent
    from security_desk.agent import INSTRUCTION

    async def search_policy(question: str) -> dict:
        return {}

    for instruction in (
        build_reporting_agent(spoken_language="Hindi", policy_tool=search_policy,
                              draft_tool=lambda: None).instruction,
        build_reporting_agent(policy_tool=search_policy).instruction,
        build_desk_live_agent(Language.ENGLISH, None, tools=[]).instruction,
        INSTRUCTION,
    ):
        assert "{" not in instruction and "}" not in instruction
