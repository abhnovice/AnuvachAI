"""Client for the employee reporting agent's live voice on Agent Runtime.

The workbench's voice loop talks to an ADK `LiveRequestQueue` and reads ADK events.
`RemoteLive` offers the same calls and yields the same events, but the agent and
Gemini 3.8 Live run on Agent Runtime (see reporting_runtime/agent.py).
"""

from __future__ import annotations

import asyncio
import base64
import json
import logging
import os
from collections.abc import AsyncIterator
from typing import Any

logger = logging.getLogger(__name__)

CONNECT_TIMEOUT = 6


def runtime_engine() -> str | None:
    engine = os.getenv("REPORTING_RUNTIME_ENGINE", "").strip()
    return engine or None


def _endpoint(engine: str) -> str:
    location = engine.split("/")[3]
    return (
        f"wss://{location}-aiplatform.googleapis.com/ws/google.cloud.aiplatform.v1beta1."
        "ReasoningEngineExecutionService/BidiQueryReasoningEngine"
    )


def _token() -> str:
    import google.auth
    import google.auth.transport.requests

    credentials, _ = google.auth.default(
        scopes=["https://www.googleapis.com/auth/cloud-platform"]
    )
    credentials.refresh(google.auth.transport.requests.Request())
    return credentials.token


class RemoteLive:
    """A LiveRequestQueue look-alike that forwards to Agent Runtime."""

    def __init__(self, socket: Any) -> None:
        self._socket = socket
        self._outbox: asyncio.Queue[dict | None] = asyncio.Queue()
        self._sender = asyncio.create_task(self._send())
        self._closed = False

    @classmethod
    async def connect(cls, engine: str, setup: dict[str, Any], connector=None) -> RemoteLive:
        if connector is None:
            from websockets.asyncio.client import connect

            token = await asyncio.to_thread(_token)
            socket = await asyncio.wait_for(
                connect(
                    _endpoint(engine),
                    additional_headers={"Authorization": f"Bearer {token}"},
                    max_size=None,
                ),
                CONNECT_TIMEOUT,
            )
        else:
            socket = await connector(engine)
        await socket.send(json.dumps({
            "setup": {"name": engine, "class_method": "bidi_stream_query"},
        }))
        await socket.send(json.dumps({"bidi_stream_input": {"setup": setup}}))
        return cls(socket)

    async def _send(self) -> None:
        while (message := await self._outbox.get()) is not None:
            await self._socket.send(json.dumps({"bidi_stream_input": message}))

    def _put(self, message: dict) -> None:
        if not self._closed:
            self._outbox.put_nowait(message)

    # LiveRequestQueue methods used by the workbench.
    def send_realtime(self, blob: Any) -> None:
        data = blob.data if isinstance(blob.data, str) else base64.b64encode(blob.data).decode()
        if (blob.mime_type or "").startswith("audio/"):
            self._put({"audio": data})
        else:
            self._put({"image": {"mime_type": blob.mime_type, "data": data}})

    def send_content(self, content: Any, partial: bool = False) -> None:
        text = "".join(part.text or "" for part in content.parts or [])
        self._put({"text": text, **({"partial": True} if partial else {})})

    def send_audio_stream_end(self) -> None:
        self._put({"audio_end": True})

    def close(self) -> None:
        if self._closed:
            return
        self._put({"close": True})
        self._closed = True
        self._outbox.put_nowait(None)

    async def events(self) -> AsyncIterator[Any]:
        from google.adk.events import Event

        try:
            async for raw in self._socket:
                message = json.loads(raw)
                if not isinstance(message, dict):
                    continue
                if "error" in message:
                    raise RuntimeError("Agent Runtime live session failed")
                output = message.get("bidiStreamOutput", message.get("bidi_stream_output"))
                if isinstance(output, dict):
                    yield Event.model_validate(output)
        finally:
            self.close()
            self._sender.cancel()
            await self._socket.close()


REMOTE_TEXT_TIMEOUT = 22  # The API waits 35 s, leaving time for the local fallback.


async def runtime_text_turn(
    engine: str,
    session_id: str,
    language: str,
    text: str,
    context: list[dict[str, Any]] | None,
    *,
    allow_ticket_draft: bool,
    attachment: tuple[str, bytes] | None,
    post=None,
) -> tuple[str, list[str] | None, dict[str, Any] | None] | None:
    """Run one app text turn on the reporting agent on Agent Runtime.

    Returns (reply, unknowns, ticket_draft), or None so the caller falls back.
    """
    body = {
        "class_method": "app_turn",
        "input": {
            "session_id": session_id,
            "language": language,
            "text": text,
            "context": context,
            "allow_ticket_draft": allow_ticket_draft,
            "attachment": {
                "mime_type": attachment[0],
                "data": base64.b64encode(attachment[1]).decode("ascii"),
            } if attachment else None,
        },
    }
    try:
        if post is None:
            import httpx

            token = await asyncio.to_thread(_token)
            location = engine.split("/")[3]
            async with httpx.AsyncClient(timeout=REMOTE_TEXT_TIMEOUT) as client:
                response = await client.post(
                    f"https://{location}-aiplatform.googleapis.com/v1/{engine}:query",
                    json=body, headers={"Authorization": f"Bearer {token}"},
                )
                response.raise_for_status()
                result = response.json()
        else:
            result = await post(body)
        output = result.get("output") if isinstance(result, dict) else None
        if not isinstance(output, dict) or not output.get("ok") or not output.get("reply"):
            return None
        return output["reply"], output.get("unknowns"), output.get("ticket_draft")
    except Exception as error:  # noqa: BLE001 - the caller falls back to the local agent
        logger.warning("Agent Runtime text unavailable, using local: %s", type(error).__name__)
        return None
