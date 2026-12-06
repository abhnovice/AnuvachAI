# Security Desk agent

As of 6 December 2026. Security staff ask questions about incidents and policy in plain language. The agent is read-only. Tickets are changed only in the admin console.

Code: `services/agents/security_desk`. The same tools can be used in two ways.

```mermaid
flowchart TB
  S["Security staff"]
  S --> PG["Gemini Enterprise app anuvach-security<br/>or the Agent Runtime playground"]
  S --> CON["Admin console assistant<br/>Security Desk voice, Gemini 3.8 Live"]
  S --> GEB["Gemini Enterprise Business"]

  PG --> AG["ADK agent on Agent Runtime<br/>us-central1, gemini-3.5-flash-lite"]
  GEB -->|"Google sign-in, MCP over HTTPS"| MCP["MCP server<br/>built, not deployed"]

  AG --> T["Read-only tools<br/>allowed users only"]
  CON -->|"Cloud Run, /api/desk/live"| T
  MCP --> T
  T -->|incidents| FS[("Firestore")]
  T -->|"policy search, service account token"| API["Fastify /service/v1/knowledge"]
  API --> BR["Agent bridge"] --> DB[("AlloyDB<br/>live knowledge base")]
```

## Status

| Part | State |
| --- | --- |
| ADK agent on Agent Runtime | Deployed in `us-central1` |
| Agent connected to the live knowledge base | Yes, through the knowledge routes on Cloud Run. Checked on 3 December 2026 |
| Registered in Gemini Enterprise | Yes, as **Anuvach Security Desk** in the app `anuvach-security`, enabled. See [where Gemini Enterprise is used](gemini-enterprise.md) |
| Voice in the admin console | Yes. The console's assistant mic talks to the same tools through Gemini 3.8 Live in Cloud Run (`/api/desk/live`). This path does not use Agent Runtime |
| MCP server for Business edition | Built and tested locally, not deployed. It needs an OAuth client |

Gemini Enterprise Business does not support full-code agents built outside it ([edition comparison](https://docs.cloud.google.com/gemini/enterprise/docs/editions)). Whether the Business account offers custom MCP servers has not been confirmed.

## Tools

| Tool | Answers |
| --- | --- |
| `list_incidents` | What to handle first: highest severity, then oldest |
| `get_incident` | Reported facts, work details, AI assessment and open questions for one ticket |
| `incident_trends` | Counts by category, severity and status against the previous period |
| `reporting_clock` | Time left in CERT-In's 6-hour window, as a planning aid only |
| `search_policy` | Cited policy passages |
| `list_knowledge_documents` | Which documents exist and whether they are in use |

Employee identity and chat transcripts are never returned. A severity is marked `reviewed` (by a person) or `suggested` (by AI).

## One question

```mermaid
sequenceDiagram
  actor S as Security staff
  participant A as Agent
  participant F as Firestore
  participant K as Backend knowledge route
  S->>A: What should I handle first, and what does policy say?
  A->>A: Is this user on the access list?
  A->>F: Open incidents
  F-->>A: Ranked list
  A->>K: Question, with a Google-signed service token
  K->>K: Checks signature, audience and service account
  K-->>A: Cited passages from active documents
  A-->>S: Answer with ticket IDs and citations
```

## Access

- **Users:** `SECURITY_DESK_ALLOWED_USERS` lists who may use the tools. Empty means nobody. The agent compares it with the user ID supplied by the caller. Anyone with permission to query the agent in Google Cloud can choose that ID, so limit who has that permission.
- **Service account:** `security-desk` can read Firestore, call models and write logs. It has no database password.
- **Knowledge routes:** `GET /service/v1/knowledge` and `POST /service/v1/knowledge/search`. They exist only when the backend has `DESK_SERVICE_ACCOUNT`. They accept only that account's Google-signed token and cannot change documents.
- **MCP server:** each call needs a Google access token issued to our own OAuth client (`DESK_OAUTH_CLIENT_ID`), with a verified email on the access list. Never use "No authentication".

If `KNOWLEDGE_URL` is set and the lookup fails, the agent says policy search is unavailable. It does not fall back to templates, because an administrator may have switched them off. Without `KNOWLEDGE_URL`, it uses the five bundled templates.

## Deploy the agent

From a folder that holds `security_desk/` (with a filled `.env`, see `.env.example`) and `Grounding_Sources/` (the five policy templates):

```bash
adk deploy agent_engine --project PROJECT --region us-central1 \
  --display_name "Anuvach Security Desk" \
  --service_account security-desk@PROJECT.iam.gserviceaccount.com \
  --extra_packages Grounding_Sources security_desk
```

Add `--agent_engine_id ID` to update an existing agent. `--region` overrides `GOOGLE_CLOUD_LOCATION`, so the model location is set separately with `SECURITY_DESK_MODEL_LOCATION=global`.

Connect the backend once:

```bash
gcloud run services update anuvachai-git --project PROJECT --region asia-south1 \
  --update-env-vars DESK_SERVICE_ACCOUNT=security-desk@PROJECT.iam.gserviceaccount.com
```

## Connect Gemini Enterprise Business

1. Confirm the account offers a custom MCP server.
2. Create a Google OAuth client of type Web application, with the redirect URI shown in that form.
3. Deploy `security_desk/Dockerfile` to Cloud Run with `DESK_OAUTH_CLIENT_ID`, `DESK_MCP_URL`, `SECURITY_DESK_ALLOWED_USERS`, `FIRESTORE_PROJECT` and `KNOWLEDGE_URL`. The server never needs the client secret.
4. In the form, use the `/mcp` address, Google's authorization and token addresses, and the scopes `openid email`.

## Limits

- Reports are stored in India. The hosted agent runs in the United States and its model uses Google's global endpoint. Use sample data only.
- The access list depends on Gemini Enterprise passing the user's email to a registered agent. This has not been tested.
- The admin console's typed assistant is separate. It is one Gemini call over a summary of reports, without these tools or the knowledge base. Its voice mode uses the Security Desk tools, as above.
