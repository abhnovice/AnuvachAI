import time

import pytest

pytest.importorskip("mcp")
from starlette.testclient import TestClient
from test_security_desk import NOW, FakeSource

from security_desk.incidents import incident_tools
from security_desk.knowledge import knowledge_tools
from security_desk.mcp_server import GoogleUserVerifier, build_server

GOOD = {"aud": "our-client", "email": "Analyst@example.com", "email_verified": "true"}
TOKENS = {
    "good": GOOD,
    "other-app": {**GOOD, "aud": "another-client"},
    "stranger": {**GOOD, "email": "stranger@example.com"},
    "unverified": {**GOOD, "email_verified": "false"},
    "no-email": {"aud": "our-client"},
    "expired": {**GOOD, "exp": "1"},
}


@pytest.fixture
def post(monkeypatch):
    monkeypatch.setenv("DESK_OAUTH_CLIENT_ID", "our-client")
    monkeypatch.setenv("SECURITY_DESK_ALLOWED_USERS", "analyst@example.com")
    monkeypatch.delenv("KNOWLEDGE_URL", raising=False)
    verifier = GoogleUserVerifier(lambda token: {"exp": str(int(time.time()) + 600), **TOKENS[token]})
    tools = [*incident_tools(FakeSource(), lambda: NOW), *knowledge_tools()]
    with TestClient(build_server(tools, verifier).streamable_http_app()) as client:

        def send(token, method="tools/list", params=None):
            headers = {"Accept": "application/json, text/event-stream"}
            if token:
                headers["Authorization"] = f"Bearer {token}"
            body = {"jsonrpc": "2.0", "id": 1, "method": method, "params": params or {}}
            return client.post("/mcp", json=body, headers=headers)

        yield send


@pytest.mark.parametrize("token", [None, "unknown", *[name for name in TOKENS if name != "good"]])
def test_rejects_everyone_except_listed_users_of_our_client(post, token):
    assert post(token).status_code == 401


def test_rejects_everyone_when_no_client_is_configured(post, monkeypatch):
    monkeypatch.delenv("DESK_OAUTH_CLIENT_ID")
    assert post("good").status_code == 401


def test_lists_read_only_tools_and_answers(post):
    tools = post("good").json()["result"]["tools"]
    assert {tool["name"] for tool in tools} == {
        "list_incidents", "get_incident", "incident_trends", "reporting_clock",
        "search_policy", "list_knowledge_documents",
    }
    assert all(tool["annotations"]["readOnlyHint"] for tool in tools)
    assert all("tool_context" not in str(tool["inputSchema"]) for tool in tools)

    call = {"name": "list_incidents", "arguments": {"limit": 1}}
    result = post("good", "tools/call", call).json()["result"]
    assert "ANV-3" in result["content"][0]["text"]
    assert "private" not in str(result)
