# Where Gemini Enterprise is used

As of 6 December 2026. Anuvach.AI has two agents on Gemini Enterprise. Both are ADK agents hosted on Agent Runtime (Gemini Enterprise Agent Platform) and registered in the Gemini Enterprise app `anuvach-security`. Everything else calls Gemini directly from the Cloud Run backend.

```mermaid
flowchart TB
  subgraph GE["Gemini Enterprise app: anuvach-security"]
    GEUI["Gemini Enterprise web app<br/>staff chat with registered agents"]
  end
  subgraph AR["Agent Runtime, us-central1"]
    DESK["Anuvach Security Desk<br/>read-only incidents and policy"]
    REP["Anuvach Employee Reporting<br/>Gemini 3.8 Live voice, Gemini 3.8 Flash text"]
  end
  APP["Employee app<br/>voice and typed chat"]
  CR["Cloud Run backend<br/>Fastify API and Python bridge"]
  KB[("AlloyDB knowledge base")]
  FS[("Firestore reports")]

  GEUI --> DESK
  GEUI --> REP
  APP --> CR
  CR -->|"voice: bidirectional stream"| REP
  CR -->|"typed turn: app_turn query"| REP
  CR -.->|"if Agent Runtime fails"| LOCAL["Same agent, run locally in the bridge"]
  REP -->|"search_policy, service token"| CR
  DESK -->|"search_policy, service token"| CR
  DESK -->|reads| FS
  CR --> KB
```

## Every place it is used

| Where | What runs on Gemini Enterprise | Model | Fallback |
| --- | --- | --- | --- |
| Employee app, voice (Check tab mic) | Anuvach Employee Reporting, through `bidi_stream_query` on Agent Runtime | `gemini-3.8-live` | The bridge runs the same agent locally if Agent Runtime cannot be reached |
| Employee app, typed chat during a voice session | The same live session on Agent Runtime | `gemini-3.8-live` | As above |
| Employee app, typed chat without voice | Anuvach Employee Reporting, through its `app_turn` method | `gemini-3.8-flash`, global endpoint | Local text agent after 22 seconds or any error |
| Gemini Enterprise web app | Staff chat with **Anuvach Security Desk** (incident ranking, trends, CERT-In clock, cited policy) | `gemini-3.5-flash-lite` | None |
| Gemini Enterprise web app | Staff can also try **Anuvach Employee Reporting** with typed questions | `gemini-3.8-flash` | None |

Both agents search the live knowledge base through `/service/v1/knowledge`, with a Google-signed token for the `security-desk` service account. So a policy switched on or off in the admin console changes their answers too.

The reporting agent on Agent Runtime is built from the same code as the local one, `build_reporting_agent` in `services/agents/anuvach_agents/reporting_agent.py`. Its instructions, tools and live settings are the same, and `services/agents/tests/test_reporting_runtime.py` checks this. This includes asking the employee for the details an SOP lists and putting the answers in the ticket.

## What does not use Gemini Enterprise

These call Gemini directly from the Cloud Run backend:

| Feature | Where |
| --- | --- |
| Ticket triage and suggested severity | ADK triage agent over A2A, port 8011 |
| Admin console assistant, typed | `/internal/admin/assistant` |
| Admin console assistant, voice (Security Desk voice) | `/api/desk/live`. It uses the Security Desk tools, but runs in Cloud Run, not on Agent Runtime |
| Policy recommendations tab | `/internal/admin/policy-recommendations` |
| Translation of descriptions and assessments | `/internal/reporting/translate`, `/internal/admin/assessment-translation` |
| Policy embeddings | `gemini-embedding-001` |

## Check that the app is using it

- Cloud Run logs `Agent Runtime voice unavailable, using local` or `Agent Runtime text unavailable, using local` when it falls back. No such line means the turn ran on Gemini Enterprise.
- The Agent Runtime logs for Anuvach Employee Reporting show `Serving bidi stream query` for each voice session and `app_turn` for each typed turn.
- On 6 December 2026, 56 app voice sessions in two hours ran on Agent Runtime, with no fallbacks.

## Settings

| Setting | Where | Purpose |
| --- | --- | --- |
| `REPORTING_RUNTIME_ENGINE` | Cloud Run | Resource name of the Anuvach Employee Reporting engine. Empty means the app uses the local agent only |
| `REPORTING_LIVE_MODEL`, `REPORTING_TEXT_MODEL` | Agent Runtime engine | `gemini-3.8-live` and `gemini-3.8-flash` |
| `KNOWLEDGE_URL` | Both engines | Base address of the backend's knowledge routes |
| `SECURITY_DESK_ALLOWED_USERS` | Security Desk engine, Cloud Run | Who may use the Security Desk tools. Cloud Run includes `anuvach-console` for console voice |

## Deploy and register

Anuvach Employee Reporting (code in `services/agents/reporting_runtime`). It needs a pickle deploy, a staging bucket and `agent_server_mode: EXPERIMENTAL` for bidirectional streaming:

```bash
cd services/agents
export KNOWLEDGE_URL=...   # copy from the existing engine; do not print it
PYTHONPATH=. python -m reporting_runtime.deploy --project PROJECT --engine ENGINE_ID
```

Leave out `--engine` to create a new engine. Then register it in the Gemini Enterprise app with a `POST` to `.../engines/anuvach-security/assistants/default_assistant/agents` (Discovery Engine `v1alpha`), using an `adkAgentDefinition` that names the engine.

Anuvach Security Desk: see [Security Desk](security-desk.md#deploy-the-agent).

A push to `main` does not redeploy either agent. Redeploy the reporting agent whenever `reporting_agent.py` or `reporting_runtime/` changes.

## Limits

- Agent Runtime runs in `us-central1`, and the text model uses Google's global endpoint. Reports are stored in India. Use sample data only.
- Sessions on Agent Runtime are kept in memory per instance. The managed session store returned permission errors in the experimental server mode. The app sends recent chat as context, so a new instance can continue a conversation.
- The Gemini Enterprise web app does not offer voice for custom agents. Voice for the reporting agent is reached through the employee app.
