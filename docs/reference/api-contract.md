# API v1

Local base: `http://127.0.0.1:3000/api/v1`. The hosted service requires a Firebase ID token as `Authorization: Bearer TOKEN` on every v1 route. See [access](../architecture/system.md#access). JSON bodies; errors use `{ "error": "message", "details": [...] }` with details for validation errors. Unknown body/query fields are rejected. Dates are UTC ISO 8601; server timestamps describe receipt/update, not the incident time.

## Creation

`POST /reports`, header `Idempotency-Key: CLIENT_UUID` (8–128 characters):

```json
{
  "employeeId": "demo-employee",
  "description": "Sample IT caller asked me to install an app and share a code.",
  "language": "english",
  "incidentType": "support_call",
  "appName": "",
  "evidenceNotes": "",
  "observations": [],
  "confirmed": true
}
```

Description: trimmed 10–5000 characters. Languages: `english | hindi | mixed | ta | te | bn | kn | ml | ur | pa`. Incident types: `support_call | suspicious_message | mistaken_report | other | email_phishing | messaging_phishing | voice_phishing | deepfake_impersonation | qr_phishing | payment_fraud | mfa_fatigue | remote_access_scam`. Optional appName max 200; evidenceNotes max 5000; both default to empty. Observations default to empty, max 10. Confirmation must be true.

Optional `workDetails` holds `department`, `location`, `jobRole` and `device`. Each is optional, trimmed and 1–100 characters. Other keys, including a name, are rejected. The app fills it from the [employee profile](../architecture/system.md#employee-profile). It is stored in `facts`, shown to administrators and sent to triage as one employee statement.

Optional `reporting` holds the conversation language, up to 12 transcript turns and up to 12 unknowns.

An observation has `check: secure_screen_lock`, `platform: android`, boolean `value`, ISO `checkedAt`, and `source: client_public_api`. Value means configured/not configured, not security severity. Observation results are client-reported.

Returns 201 with report on first creation; same normalized payload/key returns the existing report with 200. A different payload with the same key returns 409. The client preserves the original key/payload on failure.

Report: `id` (ANV-prefixed UUID), `facts`, `createdAt`, `updatedAt`, `status`, `assignment` (null or team/reviewer), `version` (starts at 1). Status starts at `submitted`.

## Reads

- `GET /reports`: report array, newest first. Optional `employeeId=demo-employee`, `status`, `incidentType` exact filters, plus optional `days=30|90|180` for a UTC receipt window. Omit days to preserve full history.
- `GET /reports/:id`: employee report view.
- `GET /reports/:id?view=admin`: adds `audit`, triage or saved assessment, `incidentCategory` and `queueSeverity`. `policyCitations` and `aiSeverity` are always null and kept for older clients. `assess=true` requests a missing assessment.
- `GET /reports/:id?translate=LANG`: returns a translated description only.
- `GET /health` lives outside the v1 prefix and reports `firebase-authenticated` or `local-demo-no-auth`.

Admin notes are represented as note events in audit. Employee views exclude them. No pagination in this small local demo.

## Administrator overview

`GET /dashboard?days=90&incidentType=support_call` supplies computed dashboard analytics. days defaults to 90 and accepts 30, 90 or 180; incidentType is optional. The response includes `scope`, `metrics`, `weekly`, `monthly`, `incidentMix`, `statusCounts`, `statusMatrix`, `turnaround` and `assignments`. Missing duration/ratio denominators return null rather than fabricated zeroes. Status filtering belongs to the queue, not this endpoint. See [dashboard-metrics.md](dashboard-metrics.md) for population, time-window, comparison and closure definitions.

## Administrator mutations

Every body includes integer `expectedVersion` matching the report version. Successful changes increment version and return refreshed admin detail.

| Endpoint                        | Additional body                        |
| ------------------------------- | -------------------------------------- |
| `PATCH /reports/:id/status`     | `status: submitted                     | in_review                                                | awaiting_employee | closed` |
| `PATCH /reports/:id/assignment` | `team: security                        | data_protection`, optional `reviewer` max 100 characters |
| `POST /reports/:id/notes`       | `text`, trimmed 1–5000 characters      |
| `POST /reports/:id/escalations` | `confirmed: true`, `decision: escalate | do_not_escalate`, `reason` trimmed 3–5000 characters     |

Escalate sets status to `escalated`; do_not_escalate records the decision without changing status. Escalated tickets can subsequently be moved to any ordinary status by a reviewer. Suggested severity comes from triage and is reviewed by an administrator.

Audit events have increasing `sequence`, report association in storage, an `actor` (the Firebase UID, or a fixed sample name in local mode), `action`, UTC `at`, and event `data`. Creation and each successful admin mutation add exactly one event atomically. Rejected and stale requests add none; idempotent creation retries add none.

Errors: 400 invalid input/confirmation; 404 missing ticket; 409 conflicting key or stale version; 500 storage/internal failure. Clients retain drafts on failure and refresh before resolving stale admin edits.

`POST /reports/:id/severity-review` takes `severity`. `POST /reports/:id/triage-review` takes `proposalId`, `severity`, `team` and optional `incidentType`.

## Reporting assistant

| Endpoint | Purpose |
| --- | --- |
| `POST /reporting/turns` | One text turn: `sessionId` (UUID), `language`, `text`, optional `context` (up to 12 turns) and `attachment` (image, video or PDF, up to 8 MB). Returns `reply`, `unknowns` and sometimes `ticketDraft`. |
| `GET /reporting/voice/stream` | Live voice WebSocket. Query: `language`, optional `voice=female\|male`, `ticketDraft=1`. |
| `POST /reporting/access-briefing` | Short briefing from app and permission counts. |

When `context` is supplied, it replaces the server's memory of that chat. The app puts saved work details in the first context turn. Neither endpoint creates a ticket.

## Knowledge base (administrators)

| Endpoint | Purpose |
| --- | --- |
| `GET /admin/knowledge` | List documents and indexing state |
| `GET /admin/knowledge/:id` | Read a document's passages |
| `POST /admin/knowledge` | Add a PDF, Word, Markdown or text file, up to 5 MB. Optional `active: false` saves it switched off, as a draft |
| `PATCH /admin/knowledge/:id` | Switch a document on or off |
| `POST /admin/knowledge/index` | Embed passages that are still pending |

See [knowledge base architecture](../architecture/knowledge-base.md).

## Policy recommendations (administrators)

| Endpoint | Purpose |
| --- | --- |
| `POST /admin/policy-recommendations` | Body `{ "language": "en" }`, any console language code. Reads up to 80 closed tickets with their notes and escalation decisions, and returns `ticketCount`, `summary` and up to six `recommendations`. Each has `title`, `priority`, `change_type`, `policy_title`, `section`, `finding`, `proposed_text`, `details_to_gather` and `evidence_ticket_ids`. With no closed tickets it returns an empty list without calling Gemini |

## Knowledge base (Security Desk agent)

These sit outside the v1 prefix and exist only when `DESK_SERVICE_ACCOUNT` is set. They need a Google-signed ID token for that service account with the audience `anuvach-knowledge`. Anything else gets 401.

| Endpoint | Purpose |
| --- | --- |
| `GET /service/v1/knowledge` | List documents |
| `POST /service/v1/knowledge/search` | `question`, 1 to 500 characters. Returns `ok`, `status` and cited `passages` |

## Other administrator endpoints

`GET /admin/notifications`, `POST /admin/assistant` (website assistant) and `POST /admin/assessment-translation`.
