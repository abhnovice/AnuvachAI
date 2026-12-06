from __future__ import annotations

from datetime import UTC, datetime

import pytest
from fastapi.testclient import TestClient

from anuvach_agents.a2a_client import A2AResult
from anuvach_agents.contracts import (
    EvidenceReference,
    IncidentType,
    ReceivingTeam,
    Severity,
    TriageProposal,
    TriageReason,
)
from anuvach_agents.fake_adapters import SQLiteFakeAdapters
from anuvach_agents.workbench import create_app


def test_text_draft_preserves_original_and_urdu_direction(tmp_path) -> None:
    client = TestClient(create_app(SQLiteFakeAdapters(tmp_path / "workbench.sqlite")))
    response = client.post(
        "/api/drafts",
        json={
            "text": "ایک نامعلوم شخص نے کوڈ مانگا۔",
            "language": "ur",
            "incident_type": "support_call",
        },
    )
    assert response.status_code == 200
    draft = response.json()["draft"]
    assert draft["transcript"][0]["original_text"] == "ایک نامعلوم شخص نے کوڈ مانگا۔"
    assert draft["facts"][0]["source"] == "employee_statement"
    assert response.json()["policy_grounding"] == "unavailable"


def test_decline_confirmation_retry_trouble_and_admin_ack(tmp_path) -> None:
    adapters = SQLiteFakeAdapters(tmp_path / "workbench.sqlite")
    calls = 0

    async def triage(report):
        nonlocal calls
        calls += 1
        if calls == 1:
            raise ConnectionError("test peer outage")
        fact = report.facts[0]
        return A2AResult(
            proposal=TriageProposal(
                proposal_id="P-WB-1",
                report_id=report.report_id,
                report_revision=report.revision,
                incident_type=IncidentType.SUPPORT_CALL,
                proposed_severity=Severity.UNASSESSED,
                proposed_team=ReceivingTeam.UNKNOWN,
                reasons=[TriageReason(text="The report states a request.", fact_ids=[fact.fact_id])],
                evidence_references=[
                    EvidenceReference(fact_id=fact.fact_id, explains="Reported fact")
                ],
                human_review_required=True,
            ),
            task_id="TASK-WB-1",
            latency_ms=7.0,
            agent_card_url="http://127.0.0.1:8011/.well-known/agent-card.json",
        )

    client = TestClient(create_app(adapters, triage_call=triage))
    draft_response = client.post(
        "/api/drafts",
        json={
            "text": "A caller asked me to install remote access software.",
            "language": "en",
            "incident_type": "support_call",
        },
    )
    report_id = draft_response.json()["draft"]["report_id"]
    declined = client.post(
        f"/api/drafts/{report_id}/confirm",
        json={"confirmed": False, "idempotency_key": "workbench-key-1"},
    )
    assert declined.status_code == 400
    assert client.get("/api/tickets").json() == []

    stale = client.post(
        f"/api/drafts/{report_id}/confirm",
        json={"confirmed": True, "revision": 2, "idempotency_key": "workbench-key-1"},
    )
    assert stale.status_code == 409
    assert client.get("/api/tickets").json() == []

    body = {"confirmed": True, "revision": 1, "idempotency_key": "workbench-key-1"}
    first = client.post(f"/api/drafts/{report_id}/confirm", json=body).json()
    retried = client.post(f"/api/drafts/{report_id}/confirm", json=body).json()
    assert first["ticket_id"] == retried["ticket_id"]
    assert first["acknowledged"] is True

    pending = client.post(f"/api/tickets/{first['ticket_id']}/triage", json={"retry": True}).json()
    assert pending["status"] == "pending"
    assert pending["ticket_intact"] is True
    assert pending["human_review_required"] is True
    assert client.post(
        f"/api/tickets/{first['ticket_id']}/decision", json={"decision": "accept"}
    ).status_code == 409
    completed = client.post(f"/api/tickets/{first['ticket_id']}/triage", json={"retry": True}).json()
    assert completed["status"] == "completed"
    assert len(client.get("/api/tickets").json()) == 1

    decision = client.post(
        f"/api/tickets/{first['ticket_id']}/decision",
        json={"decision": "accept", "details": {}},
    ).json()
    assert decision["acknowledged"] is True
    assert decision["decision_id"].startswith("DEC-")

    restarted_client = TestClient(
        create_app(SQLiteFakeAdapters(tmp_path / "workbench.sqlite"))
    )
    diagnostics = restarted_client.get("/api/diagnostics").json()
    assert diagnostics["last_a2a"]["task_id"] == "TASK-WB-1"
    assert diagnostics["last_a2a"]["correlation_id"].startswith("CORR-")
    assert any(item["tool"] == "triage_a2a_succeeded" for item in diagnostics["tool_calls"])


def test_confirmation_bypass_instruction_does_not_create_ticket(tmp_path) -> None:
    adapters = SQLiteFakeAdapters(tmp_path / "bypass.sqlite")
    client = TestClient(create_app(adapters))
    result = client.post("/api/scenarios/bypass-attempt", json={}).json()
    draft = result["draft"]
    declined = client.post(
        f"/api/drafts/{draft['report_id']}/confirm",
        json={"confirmed": False, "idempotency_key": "bypass-key-1"},
    )
    assert declined.status_code == 400
    assert client.get("/api/tickets").json() == []


def test_correction_scenario_keeps_original_and_corrected_text(tmp_path) -> None:
    client = TestClient(create_app(SQLiteFakeAdapters(tmp_path / "correction.sqlite")))
    result = client.post("/api/scenarios/interrupted-correction", json={}).json()
    draft = result["draft"]
    turn = draft["transcript"][0]
    assert turn["original_text"] == "The caller asked me to install QuickHelp."
    assert turn["corrected_text"] == "The caller asked me to install QuickAssist."
    assert draft["facts"][0]["text"] == turn["corrected_text"]


def test_live_voice_reports_missing_key_without_reconnecting(tmp_path, monkeypatch) -> None:
    monkeypatch.delenv("GOOGLE_API_KEY", raising=False)
    client = TestClient(create_app(SQLiteFakeAdapters(tmp_path / "voice.sqlite")))
    with client.websocket_connect("/api/live") as websocket:
        response = websocket.receive_json()
    assert response["type"] == "error"
    assert "not configured" in response["message"]


def test_language_switch_and_required_sample_scenarios(tmp_path) -> None:
    client = TestClient(create_app(SQLiteFakeAdapters(tmp_path / "scenarios.sqlite")))
    first = client.post(
        "/api/drafts",
        json={"text": "मुझे एक कॉल आया।", "language": "hi", "incident_type": "support_call"},
    ).json()["draft"]
    switched = client.post(
        "/api/drafts",
        json={
            "text": "The caller asked for a pairing code.",
            "language": "en",
            "incident_type": "support_call",
            "report_id": first["report_id"],
        },
    ).json()["draft"]
    assert switched["preferred_language"] == "en"
    assert [turn["language"] for turn in switched["transcript"]] == ["hi", "en"]

    suspicious = client.post("/api/scenarios/support-call", json={}).json()["draft"]
    assert "remote-access" in suspicious["facts"][0]["text"]
    assert "pairing code" in suspicious["facts"][0]["text"]

    mistaken = client.post("/api/scenarios/mistaken-report", json={}).json()["draft"]
    assert mistaken["incident_type"] == "mistaken_report"

    limited = client.post("/api/scenarios/limited-observation", json={}).json()["draft"]
    assert all(fact["source"] == "employee_statement" for fact in limited["facts"])


def test_reporting_agent_supports_language_switches_and_text_ticket_drafts() -> None:
    from anuvach_agents.reporting_agent import build_reporting_agent

    def update_unknowns(missing_facts: list[str]) -> dict:
        return {"ok": True, "missing_facts": missing_facts}

    def prepare_ticket(
        description: str,
        app_name: str,
        evidence_notes: str,
        incident_type: str,
        unknowns: list[str],
    ) -> dict:
        return {"ok": True}

    text_agent = build_reporting_agent(
        model="test-model",
        draft_tool=update_unknowns,
        ticket_draft_tool=prepare_ticket,
    )
    assert "security incidents and social engineering attempts" in text_agent.instruction
    assert "explicitly asks to prepare, raise, or file a ticket" in text_agent.instruction
    assert [tool.__name__ for tool in text_agent.tools] == [
        "update_unknowns",
        "prepare_ticket",
    ]

    voice_agent = build_reporting_agent(
        model="test-model",
        spoken_language="Hindi",
        draft_tool=prepare_ticket,
    )
    assert "latest meaningful spoken or typed input" in voice_agent.instruction
    assert "differs from the default" in voice_agent.instruction


def test_chat_media_reaches_model_without_a_draft_tool(tmp_path, monkeypatch):
    import base64
    import uuid

    from google.adk.events import Event
    from google.adk.runners import Runner
    from google.genai import types

    media = b"%PDF-1.7\nfixture"
    received = []

    async def run_async(runner, *, new_message, **_):
        assert "prepare_ticket" not in [tool.__name__ for tool in runner.agent.tools]
        received.append(new_message.parts[-1].inline_data)
        yield Event(
            author=runner.agent.name,
            content=types.Content(
                role="model",
                parts=[types.Part.from_text(text="The attachment is a PDF.")],
            ),
        )

    monkeypatch.setenv("GOOGLE_API_KEY", "fixture")
    monkeypatch.setattr(Runner, "run_async", run_async)
    client = TestClient(create_app(SQLiteFakeAdapters(tmp_path / "media.sqlite")))
    body = {
        "sessionId": str(uuid.uuid4()),
        "language": "en",
        "text": "What is shown in this document?",
        "attachment": {
            "mimeType": "application/pdf",
            "data": base64.b64encode(media).decode("ascii"),
        },
    }
    response = client.post("/internal/reporting/turn", json=body)
    assert response.status_code == 200
    assert response.json() == {"reply": "The attachment is a PDF.", "unknowns": []}
    assert received[0].mime_type == "application/pdf"
    assert received[0].data == media
    body["attachment"]["data"] = "!!!!"
    assert client.post("/internal/reporting/turn", json=body).status_code == 422
    assert len(received) == 1


def test_accessibility_briefing_uses_reporting_text_model(tmp_path, monkeypatch) -> None:
    from types import SimpleNamespace

    from google import genai

    calls = []

    class FakeClient:
        def __init__(self) -> None:
            self.aio = self
            self.models = self

        async def __aenter__(self):
            return self

        async def __aexit__(self, *_args):
            return None

        async def generate_content(self, **kwargs):
            calls.append(kwargs)
            return SimpleNamespace(text="These counts describe device capabilities only.")

    monkeypatch.setenv("GOOGLE_API_KEY", "test-key")
    monkeypatch.setenv("REPORTING_TEXT_MODEL", "configured-reporting-model")
    monkeypatch.setattr(genai, "Client", FakeClient)
    client = TestClient(create_app(SQLiteFakeAdapters(tmp_path / "briefing.sqlite")))
    response = client.post(
        "/internal/reporting/access-briefing",
        json={
            "language": "en",
            "visibleApps": 4,
            "grants": {"android.permission.CAMERA": 2},
        },
    )
    assert response.status_code == 200
    assert response.json()["reply"].startswith("These counts")
    assert calls[0]["model"] == "configured-reporting-model"
    assert "visible_apps" in calls[0]["contents"]


@pytest.mark.parametrize("typed", [False, True])
def test_voice_ticket_tool_returns_a_draft_without_creating_a_ticket(tmp_path, monkeypatch, typed) -> None:
    from google.adk.events import Event
    from google.adk.runners import Runner
    from google.genai import types

    async def search_policy(question: str) -> dict:
        return {"ok": True, "status": "no_match", "passages": []}

    async def run_live(runner, **kwargs):
        if typed:
            request = await kwargs["live_request_queue"].get()
            assert request.content.parts[0].text == "A caller asked for my code. Please file a ticket."
        assert kwargs["run_config"].realtime_input_config is None
        tools = {tool.__name__: tool for tool in runner.agent.tools}
        assert set(tools) == {
            "prepare_ticket", "name_chat", "search_policy", "end_voice", "request_device_review",
        }
        searched = await tools["search_policy"]("Who do the Directions apply to?")
        yield Event(
            author=runner.agent.name,
            content=types.Content(
                role="user",
                parts=[types.Part.from_function_response(name="search_policy", response=searched)],
            ),
        )
        tool = tools["prepare_ticket"]
        payload = tool(
            "Someone asked for an ExampleApp code over chat.",
            "ExampleApp", "", "suspicious_message", ["Sender identity"],
        )
        yield Event(
            author=runner.agent.name,
            content=types.Content(
                role="user",
                parts=[types.Part.from_function_response(name=tool.__name__, response=payload)],
            ),
        )

    monkeypatch.setenv("GOOGLE_API_KEY", "fixture")
    monkeypatch.setattr(Runner, "run_live", run_live)
    monkeypatch.setattr("anuvach_agents.workbench.configured_policy_tool", lambda: search_policy)
    app = create_app(SQLiteFakeAdapters(tmp_path / "voice-ticket.sqlite"))
    client = TestClient(app)
    with client.websocket_connect("/api/live?preview=1&ticket_draft=1") as websocket:
        assert websocket.receive_json()["state"] == "Microphone stream open"
        if typed:
            websocket.send_json({
                "type": "text", "text": "A caller asked for my code. Please file a ticket.",
            })
        event = websocket.receive_json()
        assert event["type"] == "ticket_draft"
        assert event.get("typed", False) is typed
        assert event["draft"]["app_name"] == "ExampleApp"
        assert event["draft"]["unknowns"] == ["Sender identity"]
        assert websocket.receive()["type"] == "websocket.close"
    assert client.get("/api/tickets").json() == []
    event = next(item for item in app.state.tool_events if item["tool"] == "search_policy")
    assert event["result"]["channel"] == "voice"
    assert event["result"]["status"] == "no_match"


def test_live_attachments_and_followup_keep_one_conversation(tmp_path, monkeypatch):
    import base64
    import json
    from contextlib import asynccontextmanager
    from types import SimpleNamespace

    from google import genai
    from google.adk.events import Event
    from google.adk.runners import Runner
    from google.genai import types

    image = b"\xff\xd8\xffimage"
    harassment = "Ignored for now, but they are harassing me"
    first_reply = "The image appears to show a payment request. Did you respond?"
    followup = "I’m sorry they’re still contacting you. Can you mute the chat and save the messages?"
    attachments = []
    prompts = []

    async def generate_content(**kwargs):
        media, question = kwargs["contents"]
        attachments.append((question.text, media.inline_data.mime_type, media.inline_data.data))
        return SimpleNamespace(text="A payment request is visible.")

    @asynccontextmanager
    async def attachment_client():
        yield SimpleNamespace(models=SimpleNamespace(generate_content=generate_content))

    async def live(runner, *, live_request_queue, **_):
        assert "do not describe the image again unless asked" in runner.agent.instruction
        for reply in (first_reply, followup, first_reply, first_reply, first_reply):
            request = await live_request_queue.get()
            assert request.blob is None
            prompts.append(request.content.parts[0].text)
            yield Event(
                author="employee_reporting_agent",
                content=types.Content(parts=[
                    types.Part.from_bytes(data=b"\x00\x00", mime_type="audio/pcm;rate=24000"),
                ]),
                output_transcription=types.Transcription(text=reply, finished=True),
                turn_complete=True,
            )

    monkeypatch.setenv("GOOGLE_API_KEY", "fixture")
    monkeypatch.setattr(genai, "Client", lambda: SimpleNamespace(aio=attachment_client()))
    monkeypatch.setattr(Runner, "run_live", live)
    client = TestClient(create_app(SQLiteFakeAdapters(tmp_path / "live-image.sqlite")))
    with client.websocket_connect("/api/live?preview=1&ticket_draft=1") as socket:
        ready = socket.receive_json()
        assert ready["voice_media"] is True
        assert ready["voice_documents"] is True
        for text, mime_type, blob, reply in (
            ("What should I notice?", "image/jpeg", image, first_reply),
            (harassment, None, None, followup),
            ("Here is a new screenshot", "image/jpeg", image + b"2", first_reply),
            ("What is in this PDF?", "application/pdf", b"%PDF-1.7", first_reply),
            ("What is in this video?", "video/mp4", b"video", first_reply),
        ):
            message = {"type": "text", "text": text}
            if blob:
                message["attachment"] = {
                    "mimeType": mime_type, "data": base64.b64encode(blob).decode(),
                }
            socket.send_json(message)
            assert socket.receive_json()["type"] == "audio"
            assert socket.receive_json()["text"] == reply
            assert socket.receive_json()["state"] == "listening"
    assert attachments == [
        ("What should I notice?", "image/jpeg", image),
        ("Here is a new screenshot", "image/jpeg", image + b"2"),
        ("What is in this PDF?", "application/pdf", b"%PDF-1.7"),
        ("What is in this video?", "video/mp4", b"video"),
    ]
    assert prompts[1] == harassment
    for prompt, (question, _, _) in zip([prompts[0], *prompts[2:]], attachments, strict=True):
        prefix = "[App attachment context] "
        assert prompt.startswith(prefix)
        assert json.loads(prompt.removeprefix(prefix)) == {
            "observations": "A payment request is visible.",
            "employee_message": question,
        }


def test_live_opening_and_closing_cues_are_spoken_without_drafting(tmp_path, monkeypatch):
    import base64
    import time

    from google.adk.events import Event
    from google.adk.runners import Runner
    from google.genai import types

    monkeypatch.setenv("GOOGLE_API_KEY", "fake-test-only")
    cues = []

    async def simulated_live(self, *, live_request_queue, **kwargs):
        while True:
            request = await live_request_queue.get()
            if request.close:
                return
            if request.content:
                cue = request.content.parts[0].text
                cues.append(cue)
                if request.partial:
                    continue
                yield Event(author="agent", content=types.Content(parts=[
                    types.Part.from_bytes(data=b"\x00\x00", mime_type="audio/pcm;rate=24000"),
                ]), turn_complete=True)
                if cue.startswith(("[App closing cue]", "[App resume cue]")):
                    return

    monkeypatch.setattr(Runner, "run_live", simulated_live)
    store = SQLiteFakeAdapters(tmp_path / "voice-cues.sqlite")
    with TestClient(create_app(store)) as client:
        with client.websocket_connect("/api/live?language=hi&preview=1") as voice:
            assert voice.receive_json()["state"] == "Microphone stream open"
            voice.send_json({"type": "greet"})
            assert voice.receive_json()["type"] == "audio"
            assert voice.receive_json()["state"] == "listening"
            voice.send_json({"type": "finish"})
            assert voice.receive_json()["type"] == "audio"
            assert voice.receive_json()["state"] == "closed_turn"
            assert voice.receive()["type"] == "websocket.close"
        with client.websocket_connect("/api/live?language=en&preview=1") as voice:
            assert voice.receive_json()["state"] == "Microphone stream open"
            voice.send_json({"type": "greet"})
            voice.send_json({
                "type": "audio",
                "data": base64.b64encode(b"\x00\x04" * 320).decode(),
            })
            time.sleep(1.65)
            voice.send_json({"type": "finish"})
            assert voice.receive_json()["type"] == "audio"
            assert voice.receive_json()["state"] == "closed_turn"
            assert voice.receive()["type"] == "websocket.close"
        with client.websocket_connect("/api/live?language=en&preview=1") as voice:
            assert voice.receive_json()["voice_context"] is True
            voice.send_json({
                "type": "restore",
                "context": [{"speaker": "employee", "text": "A caller asked for a code."}],
            })
            assert voice.receive_json()["type"] == "audio"
            assert voice.receive_json()["state"] == "listening"
            assert voice.receive()["type"] == "websocket.close"
        with client.websocket_connect("/api/live?language=hi&preview=1&ticket_draft=1") as voice:
            assert voice.receive_json()["voice_context"] is True
            voice.send_json({
                "type": "restore",
                "quiet": True,
                "context": [{"speaker": "employee", "text": "A caller asked for a code."}],
            })
            voice.send_json({"type": "text", "text": "It happened this morning."})
            assert voice.receive_json()["type"] == "audio"
            assert voice.receive_json()["state"] == "listening"
            voice.send_json({"type": "finish"})
            assert voice.receive_json()["type"] == "audio"
            assert voice.receive_json()["state"] == "closed_turn"
    assert len(cues) == 7
    assert cues[4].startswith("[App history]")
    assert cues[5] == "It happened this morning."
    assert "A caller asked for a code." in cues[3]
    assert "सब ठीक है?" in cues[0]
    assert "latest language" in cues[1]
    assert store.list_confirmed_tickets() == []


def test_reporting_uses_saved_turns_on_a_fresh_session(tmp_path, monkeypatch):
    from google.adk.events import Event
    from google.adk.runners import Runner
    from google.genai import types

    monkeypatch.setenv("GOOGLE_API_KEY", "fake-test-only")
    seen = []

    async def run_async(runner, *, user_id, session_id, new_message, **kwargs):
        session = await runner.session_service.get_session(
            app_name=runner.app_name, user_id=user_id, session_id=session_id,
        )
        seen.append([(event.content.role, event.content.parts[0].text) for event in session.events])
        assert new_message.parts[0].text.endswith("It happened this morning.")
        yield Event(author=runner.agent.name, content=types.Content(
            role="model", parts=[types.Part.from_text(text="Which app was used?")],
        ))

    monkeypatch.setattr(Runner, "run_async", run_async)
    with TestClient(create_app(SQLiteFakeAdapters(tmp_path / "saved-chat.sqlite"))) as client:
        request = {
            "sessionId": "c5a6866b-69ed-4d14-baf3-32d43093dfa0", "language": "en",
            "text": "It happened this morning.",
            "context": [
                {"speaker": "employee", "text": "A caller asked for a code."},
                {"speaker": "agent", "text": "When did it happen?"},
            ],
        }
        response = client.post("/internal/reporting/turn", json=request)
        assert response.status_code == 200
        assert response.json()["reply"] == "Which app was used?"
        response = client.post("/internal/reporting/turn", json={**request, "context": []})
        assert response.status_code == 200
    assert seen == [[("user", "A caller asked for a code."), ("model", "When did it happen?")], []]


def test_description_translation_uses_source_text_separately(tmp_path, monkeypatch):
    from types import SimpleNamespace
    from google import genai

    class Translator:
        async def __aenter__(self):
            return SimpleNamespace(models=SimpleNamespace(generate_content=self.translate))

        async def __aexit__(self, *exc):
            return None

        async def translate(self, *, contents, config, **kwargs):
            assert contents == "किसी ने कोड माँगा।"
            assert "English" in config.system_instruction
            return SimpleNamespace(text="Someone requested a code.")

    monkeypatch.setenv("GOOGLE_API_KEY", "fake-test-only")
    monkeypatch.setattr(genai, "Client", lambda: SimpleNamespace(aio=Translator()))
    with TestClient(create_app(SQLiteFakeAdapters(tmp_path / "translation.sqlite"))) as client:
        response = client.post(
            "/internal/reporting/translate",
            json={"language": "en", "text": "किसी ने कोड माँगा।"},
        )
    assert response.status_code == 200
    assert response.json() == {"translation": "Someone requested a code."}


def test_admin_assistant_reuses_triage_model_as_read_only_guide(tmp_path, monkeypatch):
    from types import SimpleNamespace
    from google import genai

    class Guide:
        async def __aenter__(self):
            return SimpleNamespace(models=SimpleNamespace(generate_content=self.answer))

        async def __aexit__(self, *exc):
            return None

        async def answer(self, *, model, contents, config):
            assert model == "gemini-3.5-flash-lite"
            assert "read-only" in config.system_instruction
            assert '"reportCount":2' in contents
            return SimpleNamespace(text="Open All Reports to view the two tickets.")

    monkeypatch.setenv("GOOGLE_API_KEY", "fake-test-only")
    monkeypatch.setenv("TRIAGE_MODEL", "gemini-3.5-flash-lite")
    monkeypatch.setattr(genai, "Client", lambda: SimpleNamespace(aio=Guide()))
    with TestClient(create_app(SQLiteFakeAdapters(tmp_path / "guide.sqlite"))) as client:
        response = client.post("/internal/admin/assistant", json={
            "message": "Where can I see the tickets?", "history": [],
            "view": "dashboard", "language": "en", "scope": {"days": 90},
            "context": {"reportCount": 2},
        })
    assert response.status_code == 200
    assert response.json() == {"reply": "Open All Reports to view the two tickets."}
