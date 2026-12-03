"""Live knowledge base access through the Anuvach.AI backend.

The backend runs the same search as the employee assistant, so documents switched off in the
admin console stay out of answers here too. The agent signs in as its own service account.
"""

from __future__ import annotations

import asyncio
import logging
import os
from collections.abc import Callable
from typing import Any

from google.adk.tools.tool_context import ToolContext

from .incidents import is_allowed
from .policies import search_policy as search_templates

logger = logging.getLogger(__name__)

AUDIENCE = "anuvach-knowledge"


def _request(method: str, path: str, body: dict[str, Any] | None = None) -> dict[str, Any]:
    import requests
    from google.auth.transport.requests import Request
    from google.oauth2 import id_token

    token = id_token.fetch_id_token(Request(), AUDIENCE)
    response = requests.request(
        method,
        os.environ["KNOWLEDGE_URL"].rstrip("/") + path,
        json=body,
        headers={"Authorization": f"Bearer {token}"},
        timeout=20,
        allow_redirects=False,
    )
    response.raise_for_status()
    return response.json()


def knowledge_tools(request: Callable[..., dict[str, Any]] = _request) -> list[Callable]:
    async def call(context: ToolContext, *args: Any) -> dict[str, Any]:
        if not is_allowed(context):
            return {"ok": False, "status": "access_denied"}
        try:
            return await asyncio.to_thread(request, *args)
        except Exception as error:  # noqa: BLE001 - keep provider details out of the chat
            logger.warning("Knowledge base lookup failed: %s", type(error).__name__)
            return {"ok": False, "status": "unavailable"}

    async def search_policy(question: str, tool_context: ToolContext) -> dict[str, Any]:
        """Find cited policy passages in the knowledge base.

        Args:
            question: A short question or keywords, without personal or incident details.
        """
        if not os.getenv("KNOWLEDGE_URL"):
            return search_templates(question)
        return await call(
            tool_context, "POST", "/service/v1/knowledge/search", {"question": question[:500]}
        )

    async def list_knowledge_documents(tool_context: ToolContext) -> dict[str, Any]:
        """List knowledge base documents, their type, issuer and whether they are used."""
        if not os.getenv("KNOWLEDGE_URL"):
            return {"ok": False, "status": "not_connected"}
        result = await call(tool_context, "GET", "/service/v1/knowledge")
        if "documents" not in result:
            return result
        fields = ("title", "source_type", "issuer", "status", "passages", "indexed", "searchable")
        return {
            "ok": True,
            "documents": [{key: item.get(key) for key in fields} for item in result["documents"]],
        }

    return [search_policy, list_knowledge_documents]
