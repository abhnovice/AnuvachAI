"""Incident tools over the report documents written by services/api/src/report-store.ts."""

from __future__ import annotations

import asyncio
import logging
import os
from collections import Counter
from collections.abc import Callable
from datetime import UTC, datetime, timedelta
from typing import Any, Protocol

from google.adk.tools.tool_context import ToolContext

logger = logging.getLogger(__name__)

SEVERITY_ORDER = {"critical": 0, "high": 1, "moderate": 2, "unassessed": 3, "low": 4}
STATUSES = ("submitted", "in_review", "awaiting_employee", "escalated", "closed")
CERT_IN_HOURS = 6


class IncidentSource(Protocol):
    def since(self, created_after: str) -> list[dict[str, Any]]: ...

    def get(self, incident_id: str) -> dict[str, Any] | None: ...


class FirestoreIncidents:
    """Connects on first use, so importing the agent needs no credentials."""

    def __init__(self) -> None:
        self._db = None

    def _reports(self):
        if self._db is None:
            from google.cloud import firestore

            # The report store can live in a different project from the agent.
            self._db = firestore.Client(project=os.getenv("FIRESTORE_PROJECT") or None)
        return self._db.collection("anuvachReports")

    def since(self, created_after: str) -> list[dict[str, Any]]:
        from google.cloud.firestore_v1.base_query import FieldFilter

        query = self._reports().where(
            filter=FieldFilter("report.createdAt", ">=", created_after)
        )
        return [doc.to_dict()["report"] for doc in query.stream(timeout=15)]

    def get(self, incident_id: str) -> dict[str, Any] | None:
        doc = self._reports().document(incident_id).get(timeout=15)
        return doc.to_dict()["report"] if doc.exists else None


def _proposal(report: dict[str, Any], field: str) -> dict[str, Any]:
    return ((report.get(field) or {}).get("result") or {}).get("proposal") or {}


def _severity(report: dict[str, Any]) -> tuple[str, str | None]:
    """Mirror queueSeverity in services/api/src/app.ts: a human review always wins."""
    review = (report.get("triage") or {}).get("review") or {}
    reviewed = report.get("reviewedSeverity") or review.get("severity")
    if reviewed:
        return reviewed, "reviewed"
    proposal = _proposal(report, "assessment") or _proposal(report, "triage")
    if proposal.get("severity_explanation"):
        return proposal["proposed_severity"], "suggested"
    return "unassessed", None


def _category(report: dict[str, Any]) -> str:
    review = (report.get("triage") or {}).get("review") or {}
    return (
        review.get("incidentType")
        or _proposal(report, "triage").get("incident_type")
        or report["facts"]["incidentType"]
    )


def _summary(report: dict[str, Any]) -> dict[str, Any]:
    severity, source = _severity(report)
    return {
        "id": report["id"],
        "created_at": report["createdAt"],
        "status": report["status"],
        "category": _category(report),
        "severity": severity,
        "severity_source": source,
        "assigned_team": (report.get("assignment") or {}).get("team"),
        "summary": " ".join(report["facts"]["description"].split())[:180],
    }


def is_allowed(context: ToolContext) -> bool:
    """Fail closed: incident data needs an explicitly listed user."""
    allowed = {
        user.strip().lower()
        for user in os.getenv("SECURITY_DESK_ALLOWED_USERS", "").split(",")
        if user.strip()
    }
    return (context.user_id or "").lower() in allowed


def _iso(moment: datetime) -> str:
    # Match JavaScript's toISOString so string comparisons in Firestore stay correct.
    return moment.astimezone(UTC).isoformat(timespec="milliseconds").replace("+00:00", "Z")


def incident_tools(
    source: IncidentSource, now: Callable[[], datetime] = lambda: datetime.now(UTC)
) -> list[Callable]:
    async def read(context: ToolContext, work: Callable[[], dict[str, Any]]) -> dict[str, Any]:
        if not is_allowed(context):
            return {"ok": False, "status": "access_denied"}
        try:
            return await asyncio.to_thread(work)
        except Exception as error:  # noqa: BLE001 - keep provider details out of the chat
            logger.warning("Incident lookup failed: %s", type(error).__name__)
            return {"ok": False, "status": "unavailable"}

    def window(days: int) -> tuple[int, list[dict[str, Any]]]:
        days = max(1, min(days, 180))
        return days, source.since(_iso(now() - timedelta(days=days)))

    async def list_incidents(
        tool_context: ToolContext,
        status: str = "open",
        severity: str = "",
        days: int = 90,
        limit: int = 10,
    ) -> dict[str, Any]:
        """List incidents in priority order: highest severity first, then oldest.

        Args:
            status: "open" (everything not closed), "all", "submitted", "in_review",
                "awaiting_employee", "escalated" or "closed".
            severity: Optional: "critical", "high", "moderate", "low" or "unassessed".
            days: How many days back to look, from 1 to 180.
            limit: Maximum incidents to return, from 1 to 25.
        """
        if status not in ("open", "all", *STATUSES) or severity not in ("", *SEVERITY_ORDER):
            return {"ok": False, "status": "invalid_filter"}

        def work() -> dict[str, Any]:
            used_days, reports = window(days)
            matches = [
                item
                for item in map(_summary, reports)
                if (status == "all" or item["status"] == status
                    or (status == "open" and item["status"] != "closed"))
                and (not severity or item["severity"] == severity)
            ]
            matches.sort(key=lambda item: (SEVERITY_ORDER[item["severity"]], item["created_at"]))
            return {
                "ok": True,
                "days": used_days,
                "total_matches": len(matches),
                "incidents": matches[: max(1, min(limit, 25))],
            }

        return await read(tool_context, work)

    async def get_incident(incident_id: str, tool_context: ToolContext) -> dict[str, Any]:
        """Get one incident's reported facts, AI assessment and open questions.

        Args:
            incident_id: The ticket ID, starting with "ANV-".
        """
        if not incident_id.startswith("ANV-") or "/" in incident_id:
            return {"ok": False, "status": "invalid_id"}

        def work() -> dict[str, Any]:
            report = source.get(incident_id)
            if report is None:
                return {"ok": False, "status": "not_found"}
            proposal = _proposal(report, "assessment") or _proposal(report, "triage")
            cause = proposal.get("root_cause") or {}
            # Employee identity and the raw transcript are deliberately left out.
            return {
                "ok": True,
                **_summary(report),
                "reported_description": report["facts"]["description"],
                "reported_app": report["facts"].get("appName") or None,
                "work_details": report["facts"].get("workDetails") or None,
                "evidence_notes": report["facts"].get("evidenceNotes") or None,
                "triage_status": (report.get("triage") or {}).get("status"),
                "severity_reason": (proposal.get("severity_explanation") or {}).get("text"),
                "severity_rubric": (proposal.get("severity_rubric") or {}).get("citation"),
                "root_cause_status": cause.get("status"),
                "root_cause": (cause.get("explanation") or {}).get("text"),
                "suggested_team": proposal.get("proposed_team"),
                "unknowns": proposal.get("unknowns", []),
                "next_questions": proposal.get("recommended_next_questions", []),
                "automatically_closed": bool(report.get("autoClosure")),
            }

        return await read(tool_context, work)

    async def incident_trends(tool_context: ToolContext, days: int = 30) -> dict[str, Any]:
        """Count incidents by category, severity and status, compared with the prior period.

        Args:
            days: Length of the reporting period in days, from 1 to 90.
        """

        def work() -> dict[str, Any]:
            period = max(1, min(days, 90))
            _, reports = window(period * 2)
            boundary = _iso(now() - timedelta(days=period))
            current = [_summary(item) for item in reports if item["createdAt"] >= boundary]
            previous = Counter(_category(item) for item in reports if item["createdAt"] < boundary)
            return {
                "ok": True,
                "days": period,
                "total": len(current),
                "previous_total": previous.total(),
                "by_category": dict(Counter(item["category"] for item in current)),
                "previous_by_category": dict(previous),
                "by_severity": dict(Counter(item["severity"] for item in current)),
                "by_status": dict(Counter(item["status"] for item in current)),
            }

        return await read(tool_context, work)

    async def reporting_clock(incident_id: str, tool_context: ToolContext) -> dict[str, Any]:
        """Show time left in CERT-In's 6-hour reporting window for one incident.

        Args:
            incident_id: The ticket ID, starting with "ANV-".
        """
        if not incident_id.startswith("ANV-") or "/" in incident_id:
            return {"ok": False, "status": "invalid_id"}

        def work() -> dict[str, Any]:
            report = source.get(incident_id)
            if report is None:
                return {"ok": False, "status": "not_found"}
            submitted = datetime.fromisoformat(report["createdAt"].replace("Z", "+00:00"))
            deadline = submitted + timedelta(hours=CERT_IN_HOURS)
            return {
                "ok": True,
                "id": incident_id,
                "submitted_at": report["createdAt"],
                "deadline_if_counted_from_submission": _iso(deadline),
                "hours_remaining": round((deadline - now()).total_seconds() / 3600, 1),
                "basis": "CERT-In Directions of 28 April 2022: 6 hours from noticing an incident",
                "caution": (
                    "The window may have started before the ticket was submitted. Not every "
                    "incident or organization is covered. Legal or compliance staff must decide."
                ),
            }

        return await read(tool_context, work)

    return [list_incidents, get_incident, incident_trends, reporting_clock]
