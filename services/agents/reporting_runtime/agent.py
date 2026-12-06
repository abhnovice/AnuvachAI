"""Employee reporting agent on Agent Runtime, with live voice on Gemini 3.8 Live.

One deployed object serves two callers:
- Gemini Enterprise and other text clients call the standard ADK methods
  (`async_stream_query`), answered by the text reporting agent.
- The Anuvach.AI backend opens `bidi_stream_query` for the employee app's voice. It runs
  the same reporting agent as the backend's own voice path, on the Live model through
  Vertex AI, and streams ADK events back. The backend keeps its own path as a fallback.

The first input on a live session is a setup message:
    {"setup": {"language": "hi", "voice": "female", "preview": true, "ticket_draft": true}}
Then any of:
    {"audio": "<base64 16 kHz PCM>"}
    {"image": {"mime_type": "image/png", "data": "<base64>"}}
    {"text": "...", "partial": false}
    {"audio_end": true}
    {"close": true}
Each output is one ADK event as JSON.
"""

from __future__ import annotations

import asyncio
import base64
import logging
import os
import uuid
from typing import Annotated, Any, Literal

from pydantic import BaseModel, ConfigDict, Field, ValidationError

from agentplatform.frameworks import AdkApp
from anuvach_agents.reporting_agent import (
    REPORTING_LIVE_MODEL,
    REPORTING_TEXT_MODEL,
    build_reporting_agent,
)

logger = logging.getLogger(__name__)

LANGUAGE_NAMES = {
    "en": "English", "hi": "Hindi", "ta": "Tamil", "te": "Telugu", "bn": "Bengali",
    "kn": "Kannada", "ml": "Malayalam", "ur": "Urdu", "pa": "Punjabi",
}
LIVE_VOICES = {"female": "Kore", "male": "Charon"}
MAX_SESSION_SECONDS = 9 * 60  # Agent Runtime ends live sessions at 10 minutes.


class VoiceTicketDraft(BaseModel):
    model_config = ConfigDict(extra="forbid")
    description: str = Field(min_length=10, max_length=5000)
    app_name: str = Field(max_length=200)
    evidence_notes: str = Field(max_length=5000)
    incident_type: Literal["support_call", "suspicious_message", "mistaken_report", "other"]
    unknowns: list[Annotated[str, Field(max_length=500)]] = Field(max_length=12)


def _knowledge_search():
    """Policy search through the Anuvach.AI backend, the same search the app uses."""
    from security_desk.knowledge import _request

    async def search_policy(question: str) -> dict:
        """Find policy passages for a short question with private incident details removed."""
        if not os.getenv("KNOWLEDGE_URL"):
            return {"ok": False, "status": "unavailable"}
        try:
            return await asyncio.to_thread(
                _request, "POST", "/service/v1/knowledge/search",
                {"question": question.strip()[:500]},
            )
        except Exception as error:  # noqa: BLE001 - keep provider details out of speech
            logger.warning("Policy search failed: %s", type(error).__name__)
            return {"ok": False, "status": "unavailable"}

    return search_policy


ATTACHMENT_TURN = "[App attachment context]"


def ticket_tool(turn: dict[str, Any]):
    """prepare_ticket for one live session. `turn` tracks the current typed turn."""

    def prepare_ticket(
        description: str, app_name: str, evidence_notes: str,
        incident_type: str, unknowns: list[str],
    ) -> dict:
        """Prepare an editable ticket draft when the employee explicitly asks for it."""
        if turn.get("has_attachment"):
            return {"error": "Ask the employee to request the draft in a separate turn."}
        return _draft(description, app_name, evidence_notes, incident_type, unknowns)

    return prepare_ticket


def _draft(
    description: str, app_name: str, evidence_notes: str,
    incident_type: str, unknowns: list[str],
) -> dict:
    try:
        draft = VoiceTicketDraft(
            description=description.strip(), app_name=app_name.strip(),
            evidence_notes=evidence_notes.strip(), incident_type=incident_type,
            unknowns=unknowns,
        )
    except ValidationError:
        return {"error": "Provide a description and use the supported draft fields."}
    return {"draft": draft.model_dump(mode="json")}


def name_chat(title: str) -> dict:
    """Set a concise title for the chat once the topic is clear."""
    return {"title": " ".join(title.split())[:64]}


def end_voice() -> dict:
    """Close microphone capture when the current employee clearly signs off."""
    return {"ok": True}


def request_device_review() -> dict:
    """Ask the app to offer a consent prompt for a local device settings review."""
    return {"ok": True}


def live_agent(setup: dict[str, Any], search_policy=None, turn: dict[str, Any] | None = None):
    language = setup.get("language") if setup.get("language") in LANGUAGE_NAMES else "en"
    preview = setup.get("preview") is True
    drafts = preview and setup.get("ticket_draft") is True
    return build_reporting_agent(
        os.getenv("REPORTING_LIVE_MODEL", REPORTING_LIVE_MODEL),
        spoken_language=LANGUAGE_NAMES[language],
        draft_tool=ticket_tool(turn if turn is not None else {}) if drafts else None,
        chat_title_tool=name_chat if drafts else None,
        end_voice_tool=end_voice if preview else None,
        device_review_tool=request_device_review if drafts else None,
        policy_tool=search_policy,
    )


def live_run_config(setup: dict[str, Any]):
    from google.adk.agents.run_config import RunConfig
    from google.genai import types

    language = setup.get("language") if setup.get("language") in LANGUAGE_NAMES else "en"
    voice = LIVE_VOICES.get(setup.get("voice") or "")
    return RunConfig(
        response_modalities=[types.Modality.AUDIO],
        speech_config=types.SpeechConfig(
            voice_config=types.VoiceConfig(
                prebuilt_voice_config=types.PrebuiltVoiceConfig(voice_name=voice)
            )
        ) if voice else None,
        save_live_blob=False,
        save_input_blobs_as_artifacts=False,
        session_resumption=types.SessionResumptionConfig(),
        history_config=(
            types.HistoryConfig(initial_history_in_client_content=True)
            if setup.get("preview") is True else None
        ),
        input_audio_transcription=types.AudioTranscriptionConfig(language_codes=[language]),
        output_audio_transcription=types.AudioTranscriptionConfig(),
    )


class ReportingRuntime(AdkApp):
    """ADK app for text queries, plus a live voice method for the employee app."""

    def register_operations(self) -> dict[str, list[str]]:
        operations = super().register_operations()
        operations["bidi_stream"] = ["bidi_stream_query"]
        operations.setdefault("async", []).append("app_turn")
        return operations

    async def app_turn(
        self,
        session_id: str,
        language: str,
        text: str,
        context: list[dict[str, Any]] | None = None,
        allow_ticket_draft: bool = False,
        attachment: dict[str, str] | None = None,
    ) -> dict[str, Any]:
        """One typed turn of the employee app's chat, exactly as the backend runs it.

        Mirrors reporting_reply in workbench.py: the same agent, tools, message format,
        four-call limit and history handling. Returns the reply, staged unknowns and any
        ticket draft for the backend to apply to the app's draft.
        """
        from google.adk.agents.run_config import RunConfig
        from google.adk.events import Event
        from google.adk.runners import Runner
        from google.adk.sessions import InMemorySessionService
        from google.genai import types

        language = language if language in LANGUAGE_NAMES else "en"
        state: dict[str, Any] = {"unknowns": None, "ticket_draft": None}

        def update_draft_unknowns(missing_facts: list[str]) -> dict:
            """Update missing or uncertain details on the current unconfirmed draft."""
            if len(missing_facts) > 12 or any(
                not item.strip() or len(item) > 500 for item in missing_facts
            ):
                return {"ok": False, "error": "Supply at most 12 short, nonempty details."}
            state["unknowns"] = missing_facts
            return {"ok": True, "staged": True, "report_id": session_id}

        def prepare_ticket(
            description: str,
            app_name: str,
            evidence_notes: str,
            incident_type: str,
            unknowns: list[str],
        ) -> dict:
            """Prepare an editable ticket draft after an explicit employee request."""
            try:
                draft = VoiceTicketDraft(
                    description=description.strip(),
                    app_name=app_name.strip(),
                    evidence_notes=evidence_notes.strip(),
                    incident_type=incident_type,
                    unknowns=unknowns,
                )
            except ValidationError:
                return {
                    "ok": False,
                    "error": "Provide a description and supported draft fields.",
                }
            state["ticket_draft"] = draft.model_dump(mode="json")
            return {"ok": True, "draft": state["ticket_draft"]}

        # Without a supplied history, keep the chat in this instance's memory, like the
        # backend does; a supplied history is authoritative for restored chats.
        if context is None and attachment is None:
            service = self.__dict__.setdefault("_app_sessions", InMemorySessionService())
        else:
            service = InMemorySessionService()
        runner = Runner(
            app_name="anuvach_reporting_workbench",
            agent=build_reporting_agent(
                text_model(),
                draft_tool=update_draft_unknowns,
                ticket_draft_tool=prepare_ticket if allow_ticket_draft else None,
                policy_tool=_knowledge_search(),
            ),
            session_service=service,
        )
        session = await service.get_session(
            app_name="anuvach_reporting_workbench", user_id="sample-employee",
            session_id=session_id,
        ) or await service.create_session(
            app_name="anuvach_reporting_workbench", user_id="sample-employee",
            session_id=session_id,
        )
        for turn in context or []:
            employee = turn.get("speaker") == "employee"
            await service.append_event(session, Event(
                invocation_id=f"restore-{uuid.uuid4()}",
                author="user" if employee else runner.agent.name,
                content=types.Content(
                    role="user" if employee else "model",
                    parts=[types.Part.from_text(text=str(turn.get("text", "")))],
                ),
            ))
        parts = [types.Part.from_text(
            text=f"Preferred language: {language}. Employee statement: {text}"
        )]
        if attachment:
            parts.append(types.Part.from_bytes(
                data=base64.b64decode(attachment["data"], validate=True),
                mime_type=attachment["mime_type"],
            ))
        reply = None
        tool_errors = 0
        async for event in runner.run_async(
            user_id="sample-employee",
            session_id=session_id,
            run_config=RunConfig(max_llm_calls=4),
            new_message=types.Content(role="user", parts=parts),
        ):
            if event.error_code:
                return {"ok": False, "error": "model_event_failed", "code": str(event.error_code)[:60], "message": str(event.error_message)[:200]}
            for response in event.get_function_responses():
                result = response.response or {}
                ok = result.get("ok") is True
                tool_errors += int(not ok)
                if response.name == "prepare_ticket" and ok:
                    state["ticket_draft"] = result.get("draft")
            if event.is_final_response() and event.content:
                reply = "".join(
                    part.text or "" for part in event.content.parts or [] if not part.thought
                ) or reply
        return {
            "ok": reply is not None,
            "reply": reply,
            "unknowns": state["unknowns"],
            "ticket_draft": state["ticket_draft"],
            "tool_errors": tool_errors,
        }

    async def bidi_stream_query(self, input_queue: asyncio.Queue):
        from google.adk.live import LiveRequestQueue
        from google.adk.runners import Runner
        from google.adk.sessions import InMemorySessionService
        from google.genai import types

        os.environ.setdefault("GOOGLE_GENAI_USE_VERTEXAI", "1")
        first = await input_queue.get()
        setup = (first or {}).get("setup") or {}
        # Whether the current typed turn carried an attachment (None between turns).
        turn: dict[str, Any] = {"has_attachment": None}
        service = InMemorySessionService()
        runner = Runner(
            app_name="anuvach_reporting_live",
            agent=live_agent(setup, _knowledge_search(), turn),
            session_service=service,
        )
        session = await service.create_session(
            app_name="anuvach_reporting_live", user_id="employee-app"
        )
        queue = LiveRequestQueue()

        async def forward() -> None:
            while True:
                message = await input_queue.get()
                if not isinstance(message, dict) or message.get("close"):
                    queue.close()
                    return
                if isinstance(message.get("audio"), str):
                    raw = base64.b64decode(message["audio"], validate=True)
                    if raw and len(raw) % 2 == 0 and len(raw) <= 24576:
                        queue.send_realtime(types.Blob(data=raw, mime_type="audio/pcm;rate=16000"))
                elif isinstance(message.get("image"), dict):
                    image = message["image"]
                    if image.get("mime_type") in {"image/jpeg", "image/png", "image/webp"}:
                        queue.send_realtime(types.Blob(
                            data=base64.b64decode(image["data"], validate=True),
                            mime_type=image["mime_type"],
                        ))
                elif isinstance(message.get("text"), str):
                    text = message["text"]
                    # Typed turns set the flag; app cues ("[App opening cue]" ...) leave it.
                    if text.startswith(ATTACHMENT_TURN):
                        turn["has_attachment"] = True
                    elif message.get("partial") is not True and not text.startswith("[App "):
                        turn["has_attachment"] = False
                    queue.send_content(
                        types.Content(role="user", parts=[types.Part.from_text(
                            text=message["text"][:20000])]),
                        **({"partial": True} if message.get("partial") is True else {}),
                    )
                elif message.get("audio_end"):
                    queue.send_audio_stream_end()

        reader = asyncio.create_task(forward())
        try:
            async with asyncio.timeout(MAX_SESSION_SECONDS):
                async for event in runner.run_live(
                    user_id="employee-app", session_id=session.id,
                    live_request_queue=queue, run_config=live_run_config(setup),
                ):
                    if event.turn_complete and not event.interrupted:
                        turn["has_attachment"] = None
                    yield event.model_dump(mode="json", exclude_none=True, by_alias=True)
        finally:
            queue.close()
            reader.cancel()


def text_model():
    from google.adk.models import Gemini

    return Gemini(
        model=os.getenv("REPORTING_TEXT_MODEL", REPORTING_TEXT_MODEL),
        client_kwargs={
            "enterprise": True,
            "location": os.getenv("REPORTING_TEXT_MODEL_LOCATION", "global"),
        },
    )


def in_memory_sessions():
    # Like the Security Desk: chat sessions live in the agent's memory. The managed
    # session store refuses writes under the EXPERIMENTAL server needed for live voice.
    from google.adk.sessions import InMemorySessionService

    return InMemorySessionService()


def build_runtime() -> ReportingRuntime:
    return ReportingRuntime(
        session_service_builder=in_memory_sessions,
        agent=build_reporting_agent(
            # The text model is served from the global endpoint, not the runtime's region.
            text_model(),
            policy_tool=_knowledge_search(),
        ),
        app_name="anuvach_reporting",
    )


# Entry point for a source deploy (see deploy.py).
runtime = build_runtime()
