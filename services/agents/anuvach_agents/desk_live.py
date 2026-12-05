"""Spoken Security Desk for the admin console, on Gemini Live.

The console's typed chat goes to the Security Desk agent on Agent Runtime. Voice needs a
two-way audio stream, so this endpoint runs the same instruction and read-only incident tools
on the Live model. Only the API reaches it (it listens on localhost), and the API only opens a
session for a signed-in administrator.
"""

from __future__ import annotations

import asyncio
import base64
import logging
import os
from collections.abc import Awaitable, Callable
from typing import Any
from urllib.parse import urlsplit

from fastapi import FastAPI, WebSocket, WebSocketDisconnect

from .contracts import Language
from .reporting_agent import REPORTING_LIVE_MODEL

logger = logging.getLogger(__name__)

DESK_LIVE_USER = "anuvach-console"

VOICE_RULES = """
You are speaking aloud to a security administrator in the Anuvach.AI admin console.
- Answer in two to four short spoken sentences. No lists, headings or symbols.
- Name tickets by their type and severity, then their ID, for example "the critical
  deepfake call, ANV-b378529e". The full ID appears in the chat transcript.
- Policy search covers the switched-on knowledge base. For a list of documents, point the
  administrator to the Knowledge base page.
- Reply in {language}, the administrator's console language, unless they speak another one.
""".strip()

LANGUAGE_NAMES = {
    Language.ENGLISH: "English", Language.HINDI: "Hindi", Language.TAMIL: "Tamil",
    Language.TELUGU: "Telugu", Language.BENGALI: "Bengali", Language.KANNADA: "Kannada",
    Language.MALAYALAM: "Malayalam", Language.URDU: "Urdu", Language.PUNJABI: "Punjabi",
}


def build_desk_live_agent(
    language: Language,
    search_policy: Callable[..., Awaitable[dict]] | None,
    tools: list[Callable] | None = None,
    model: str | None = None,
):
    from google.adk.agents import LlmAgent
    from security_desk.agent import INSTRUCTION
    from security_desk.incidents import FirestoreIncidents, incident_tools

    desk_tools = tools if tools is not None else incident_tools(FirestoreIncidents())
    return LlmAgent(
        name="security_desk_voice",
        model=model or os.getenv("SECURITY_DESK_LIVE_MODEL")
        or os.getenv("REPORTING_LIVE_MODEL", REPORTING_LIVE_MODEL),
        instruction=INSTRUCTION + "\n\n"
        + VOICE_RULES.format(language=LANGUAGE_NAMES[language]),
        tools=[*desk_tools, *([search_policy] if search_policy else [])],
    )


def register_desk_live(
    app: FastAPI,
    search_policy: Callable[..., Awaitable[dict]] | None,
    configured: Callable[[], bool],
    agent_factory: Callable[..., Any] = build_desk_live_agent,
) -> None:
    @app.websocket("/api/desk/live")
    async def desk_live(websocket: WebSocket) -> None:
        origin = websocket.headers.get("origin")
        if origin and urlsplit(origin).netloc != websocket.headers.get("host"):
            await websocket.close(code=4403)
            return
        try:
            language = Language(websocket.query_params.get("language", "en"))
        except ValueError:
            await websocket.close(code=4400)
            return
        await websocket.accept()
        if not configured():
            await websocket.send_json({"type": "error", "message": "Voice is not configured."})
            await websocket.close(code=4401)
            return

        from google.adk.agents.run_config import RunConfig
        from google.adk.live import LiveRequestQueue
        from google.adk.runners import Runner
        from google.adk.sessions import InMemorySessionService
        from google.genai import types

        service = InMemorySessionService()
        runner = Runner(
            app_name="anuvach_desk_voice",
            agent=agent_factory(language, search_policy),
            session_service=service,
        )
        session = await service.create_session(
            app_name="anuvach_desk_voice", user_id=DESK_LIVE_USER
        )
        queue = LiveRequestQueue()
        run_config = RunConfig(
            response_modalities=[types.Modality.AUDIO],
            save_live_blob=False,
            input_audio_transcription=types.AudioTranscriptionConfig(),
            output_audio_transcription=types.AudioTranscriptionConfig(),
        )

        async def send_events() -> None:
            async for event in runner.run_live(
                user_id=DESK_LIVE_USER, session_id=session.id,
                live_request_queue=queue, run_config=run_config,
            ):
                if event.error_code:
                    raise RuntimeError("Gemini Live event failed")
                if event.interrupted:
                    await websocket.send_json({"type": "state", "state": "interrupted"})
                parts = event.content.parts if event.content and not event.interrupted else None
                for part in parts or []:
                    if part.inline_data and part.inline_data.data:
                        data = part.inline_data.data
                        await websocket.send_json({
                            "type": "audio",
                            "data": data if isinstance(data, str)
                            else base64.b64encode(data).decode("ascii"),
                            "mime_type": part.inline_data.mime_type or "audio/pcm;rate=24000",
                        })
                for role, transcription in (
                    ("admin", event.input_transcription), ("agent", event.output_transcription),
                ):
                    if transcription and transcription.text and not event.interrupted:
                        await websocket.send_json({
                            "type": "transcript", "role": role, "text": transcription.text,
                            "partial": not transcription.finished,
                        })
                if event.get_function_calls():
                    await websocket.send_json({"type": "state", "state": "checking"})
                if event.turn_complete and not event.interrupted:
                    await websocket.send_json({"type": "state", "state": "listening"})

        async def receive_events() -> None:
            while True:
                message = await websocket.receive_json()
                if message.get("type") == "audio":
                    encoded = message.get("data", "")
                    if not isinstance(encoded, str) or len(encoded) > 32768:
                        raise ValueError("Invalid microphone packet")
                    raw = base64.b64decode(encoded, validate=True)
                    if not raw or len(raw) % 2:
                        raise ValueError("Invalid microphone PCM")
                    queue.send_realtime(types.Blob(data=raw, mime_type="audio/pcm;rate=16000"))
                elif message.get("type") == "audio_end":
                    queue.send_audio_stream_end()

        await websocket.send_json({"type": "state", "state": "listening"})
        tasks = [asyncio.create_task(send_events()), asyncio.create_task(receive_events())]
        try:
            done, _ = await asyncio.wait(tasks, return_when=asyncio.FIRST_COMPLETED)
            for task in done:
                task.result()
            await websocket.close(code=1012)
        except WebSocketDisconnect:
            pass
        except Exception as error:  # noqa: BLE001 - keep provider details out of the console
            logger.warning("Security Desk voice failed: %s", type(error).__name__)
            app.state.errors[:] = [*app.state.errors, f"Desk voice: {type(error).__name__}"][-20:]
            try:
                await websocket.send_json({
                    "type": "error", "message": "Voice disconnected. You can keep typing.",
                })
                await websocket.close(code=1011)
            except (WebSocketDisconnect, RuntimeError):
                pass
        finally:
            queue.close()
            for task in tasks:
                task.cancel()
            await asyncio.gather(*tasks, return_exceptions=True)
