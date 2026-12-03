# Anuvach.AI Standalone Agents

The Python service runs the local reporting workbench and the A2A triage peer. Fastify calls the reporting bridge for employee turns. Local examples use sample identities and data.

## Setup

Use Python 3.11 or newer and run from the repository root:

```bash
cd services/agents
python3 -m venv .venv
.venv/bin/python -m pip install -e '.[test]'
cp -n .env.example .env
```

Enter your Gemini API key locally as `GOOGLE_API_KEY=...` in `services/agents/.env`, which Git ignores. The startup module loads this exact file before initializing the agents. Process environment values take precedence over the file. Google Gen AI also accepts `GEMINI_API_KEY`, with `GOOGLE_API_KEY` taking precedence. Keep the key in the service environment.

## Start and Test

One command starts both standalone services:

```bash
cd services/agents
.venv/bin/python -m anuvach_agents.serve
```

Open the developer workbench at <http://127.0.0.1:8000>. The A2A triage endpoint listens at <http://127.0.0.1:8011>; its card is at <http://127.0.0.1:8011/.well-known/agent-card.json>. Both bind to loopback by default. Port `3000` belongs to the Fastify API.

Run offline contract, failure-path, and A2A tests in another terminal:

```bash
cd services/agents
.venv/bin/python -m pytest
```

Stop both services with Ctrl+C. Local fake records are in ignored `services/agents/data/agents.sqlite`; use the workbench Reset control to clear them.

## Providers

The default `TRIAGE_PROVIDER=sample` runs the deterministic triage fixture over A2A. Scenario replay is deterministic even when a key is configured. Ordinary text entry uses the reporting Gemini agent when credentials are available and still saves an editable draft if Gemini is unavailable.

To use real Gemini triage, set `TRIAGE_PROVIDER=gemini`. Reporting uses `gemini-3.8-flash` for text and `gemini-3.8-live` for live voice; `TRIAGE_MODEL` defaults to `gemini-3.5-flash-lite`. Update earlier copies of `.env` that pin `TRIAGE_MODEL=gemini-2.5-flash`, or override the model settings when launching.

```bash
# From services/agents. The key is read from .env.
TRIAGE_PROVIDER=gemini REPORTING_TEXT_MODEL=gemini-3.8-flash REPORTING_LIVE_MODEL=gemini-3.8-live TRIAGE_MODEL=gemini-3.5-flash-lite .venv/bin/python -m anuvach_agents.serve

# Opt-in reporting → confirmation → A2A triage → simulated review.
REPORTING_TEXT_MODEL=gemini-3.8-flash TRIAGE_MODEL=gemini-3.5-flash-lite .venv/bin/python -m pytest --gemini -s tests/test_gemini_gate.py

# Opt-in real Live API audio transport. Requires espeak-ng and ffmpeg.
.venv/bin/python -m pytest --gemini-voice -s tests/test_gemini_voice.py
```

The tests use temporary databases. The voice test streams synthesized speech through the same localhost WebSocket used by the microphone, with audio kept in memory. Browser hardware, playback quality, barge-in and reconnect still need hands-on checks. In the browser, start the microphone, speak a sample incident, interrupt the agent during playback, then switch languages to exercise reconnection. Stop the microphone, review and correct the transcript, and confirm the draft explicitly. The text entry can be used when the voice connection drops.

Never expose port `8011` to the employee app or administrator dashboard. Later clients must use an authenticated application API. Fastify connects to the private bridge on port 8000.

## Security Desk agent

`security_desk` is a separate read-only agent for security staff, with an optional MCP server. See [Security Desk](../../docs/architecture/security-desk.md). Install `.[desk,test]` to run its tests, including the MCP ones.

## Local Views and Limits

- Employee: text fallback, language selector, native audio microphone controls, transcript, editable facts, and explicit confirmation. Raw audio is not persisted by the application.
- Admin: sample confirmed tickets, evidence-linked proposals, uncertainty, and simulated decisions.
- Diagnostics: responder labels, model IDs, connection/card state, A2A task IDs, real reporting tool calls and results, provider token counts when returned, and latency.
- Policy retrieval: opt-in for employee text and voice turns. See [Stage 4 policy grounding](#stage-4-policy-grounding).
- Language results and limits are recorded in the language matrix. Transcription quality is scored separately from text capture and audio transport.

See [the architecture and A2A sequence](../../docs/architecture/agents.md), [language matrix](../../docs/testing/language-test-matrix.md), [experiment log](../../docs/testing/experiment-log.md), and [superseded integration plan](../../docs/archive/agents-integration-plan.md).

## Local Flutter and React integration

Run the agents on loopback and point the existing API at the agent service. Start each command in its own terminal.

```bash
# From services/agents. Uses the key in the local .env.
TRIAGE_PROVIDER=gemini .venv/bin/python -m anuvach_agents.serve

# From the repository root.
AGENTS_BASE_URL=http://127.0.0.1:8000 npm run dev:api
LOCAL_API_URL=http://127.0.0.1:3000 npm run dev:admin

# From apps/mobile, with the Android emulator booted.
../../.tooling/flutter/bin/flutter test --no-pub integration_test/agent_reporting_test.dart -d emulator-5554 --dart-define=API_BASE_URL=http://10.0.2.2:3000
```

On a disposable API database, open the **STAGE3-ANDROID** report in the React queue and refresh its detail until the **AI proposal** is available. Accept the suggested severity and team or change either value and save the amendment. The review is audited separately from assignment, escalation, and ticket status. During peer outages the API keeps the ticket and retries pending triage.

For alternate ports, set `PORT` and `AGENTS_BASE_URL` for the API, `LOCAL_API_URL` for the React dev proxy, and `API_BASE_URL` for Flutter. The API owns all ticket persistence. The internal agent bridge handles reporting turns and validated A2A proposals. Use sample cases in this local integration. The workbench also supports voice.

### Stage 3 voice closeout

The Android reporting screen has an opt-in **Start voice** action. Fastify brokers bounded, in-memory PCM preview sessions to the existing Live agent. Android captures 16 kHz mono PCM16 and plays the PCM rate declared by Gemini. Interruption clears the playback queue. On connection failure, the employee can start a new voice session or keep typing. Only a finalized statement can be selected with **Use in draft**. The report text remains editable and ticket creation still requires the existing confirmation. Raw audio is streamed and released without file retention.

Report text supports English, Hindi, Tamil, Telugu, Bengali, Kannada, Malayalam, Urdu and Punjabi. Urdu uses right-to-left entry. `gemini-3.8-live` transcribed one synthesized sentence correctly in each language. Earlier models did not. See the [language matrix](../../docs/testing/language-test-matrix.md#gemini-38-live-december-2026).

Before sending real employee reports, require authenticated employee and administrator identities, enforce report ownership on all employee reads and writes, protect admin review routes with role checks, bind voice sessions and idempotency keys to the authenticated owner, and keep A2A private. Use TLS, request quotas, clear voice consent, and documented audit and transcript retention controls. The API has Firebase sign-in in the hosted trial and no access control in local mode. Stage 4 retrieval is configured in the Python service.

## Employee work details

The app may send an `[App profile]` line as the first context turn. `PROFILE_CONTEXT` in `reporting_agent.py` tells the text and voice agents how to use it. Reports carry the same details as one employee statement, and the triage instruction treats them as background that must not change severity. See [agent architecture](../../docs/architecture/agents.md#work-details).

## Stage 4 policy grounding

From the repository root, install the optional PostgreSQL driver with the agent
and test dependencies.

```bash
cd services/agents
python3 -m venv .venv
.venv/bin/python -m pip install -e '.[rag,test]'
```

Keep `ALLOYDB_PASSWORD` and `GOOGLE_API_KEY` (or `GEMINI_API_KEY`) in the
ignored `services/agents/.env` or inject them into the agent process privately.
If creating the file for the first time, use `install -m 600 /dev/null .env`.
The agent and CLI load this file and honor environment overrides. For local
development, start the proxy in another shell using your Google Cloud project ID
and Application Default Credentials.

```bash
gcloud auth application-default login
export ALLOYDB_PROJECT_ID=your-gcp-project-id
alloydb-auth-proxy --public-ip --address 127.0.0.1 --port 5432 \
  "projects/${ALLOYDB_PROJECT_ID}/locations/asia-southeast1/clusters/cluster-anu01/instances/primary"
```

The backfill re-embeds every passage made by a different model. Before running it
against the hosted database, check that the hosted service has this code and the same
`ALLOYDB_EMBEDDING_MODEL`. Otherwise its vector search stops finding documents. See
`docs/architecture/knowledge-base.md`.

The commands below run from `services/agents`. The lexical CLI needs only
the database password. Add the Gemini key before backfilling or starting the
text agent.

```bash
export ALLOYDB_HOST=127.0.0.1 ALLOYDB_PORT=5432 ALLOYDB_DATABASE=postgres ALLOYDB_USER=postgres
export ALLOYDB_EMBEDDING_MODEL=gemini-embedding-2 ALLOYDB_EMBEDDING_DIMENSION=768

.venv/bin/anuvach-policy --text-only 'What should I do if an unexpected IT support caller asks for an OTP?'
.venv/bin/anuvach-policy --text-only 'Should I install remote-access software after a support call?'
.venv/bin/anuvach-policy --text-only 'Who do the CERT-In Directions apply to?'
.venv/bin/anuvach-policy-backfill
.venv/bin/anuvach-policy 'Who do the CERT-In Directions apply to?'
.venv/bin/python -m pytest
RAG_ENABLED=true .venv/bin/python -m anuvach_agents.serve
```

Open the text workbench at <http://127.0.0.1:8000>, or start Fastify with
`AGENTS_BASE_URL=http://127.0.0.1:8000 npm run dev:api` from the repo root.
The live Stage 4 example was verified with `REPORTING_TEXT_MODEL=gemini-3.5-flash-lite`.
Set that override when starting the agents to reproduce the example.

The backfill writes missing embeddings, and replaces those made by a different model,
for every active document. Keep the model and dimension consistent across the
backfill and the agent. Embeddings from the configured model are preserved, and the search
compares vectors only from the configured model and dimension. Retrieval uses
cosine similarity, with English PostgreSQL text search only when vector search is unavailable. The
templates provide reference guidance. The CERT-In FAQ provides public
regulatory context for the entities and circumstances it describes.

The streaming runner uses the same policy lookup for spoken and typed turns. Spoken replies can name sources briefly.
Employee text policy turns use the same existing editable draft and explicit
confirmation flow as other reporting turns.

### Hosted AlloyDB proxy

The Cloud Run image bundles the AlloyDB Auth Proxy. Set `RAG_ENABLED=true`,
`ALLOYDB_HOST=127.0.0.1`, and `ALLOYDB_INSTANCE_URI` to the AlloyDB Express
instance resource name:

```text
projects/YOUR_ALLOYDB_PROJECT_ID/locations/asia-southeast1/clusters/cluster-anu01/instances/primary
```

The container starts the proxy on `ALLOYDB_PORT` (default `5432`) using the
Cloud Run service account. Give that account the AlloyDB Client and Service
Usage Consumer roles for the AlloyDB project. Supply `ALLOYDB_PASSWORD` via
Secret Manager along with the database name and user settings above.

### Saved administrator severity

The admin queue loads missing recommendations without requiring the RCA panel to
be opened. The API stores successful historical assessments (including policy
citations and explanations) with the report in SQLite or Firestore and records an
`assessment_completed` audit event. Saved recommendations survive API restarts.
The API needs `AGENTS_BASE_URL` to generate missing assessments; `RAG_ENABLED`
is configured on the Python agent service and controls policy retrieval there.
Missing configuration, agent outages, and invalid analysis are reported separately;
no policy citation is invented when retrieval is unavailable.

A tick beside an unconfirmed severity saves the recommendation as reviewed. A
cross opens the report and focuses the severity editor; saving the replacement
persists and audits it. Confirmed ratings take priority over AI recommendations.
Concurrent edits use the report version and require refresh on conflict.
