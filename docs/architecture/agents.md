# Agent architecture

As of 6 December 2026. The Python service in `services/agents` runs three agents and a set of direct Gemini calls. The Fastify API is its only intended client. Two agents also run on Gemini Enterprise: the employee reporting agent, which serves the app's voice and typed chat, and the read-only [Security Desk](security-desk.md). See [where Gemini Enterprise is used](gemini-enterprise.md).

```mermaid
flowchart TB
  API["Fastify API"] -->|POST /internal/reporting/turn| TEXT["Employee text agent<br/>ADK"]
  API -->|WebSocket /api/live| VOICE["Employee voice agent<br/>ADK and Gemini Live"]
  TEXT -->|"app_turn, first"| REP["Anuvach Employee Reporting<br/>Gemini Enterprise, Agent Runtime"]
  VOICE -->|"bidi stream, first"| REP
  API -->|WebSocket /api/desk/live| DESKV["Security Desk voice<br/>admin console, Gemini Live"]
  API -->|POST /internal/triage| WF["A2A client"]
  API -->|/internal/reporting/translate<br/>/internal/admin/*| DIRECT["Direct Gemini calls<br/>translation, briefing, website assistant,<br/>policy recommendations"]
  API -->|/internal/admin/knowledge/*| LIB["Knowledge base library"]
  WF -->|agent card, then A2A task| TRI["Triage agent<br/>port 8011"]

  TEXT --> T1["search_policy"]
  TEXT --> T2["update_draft_unknowns"]
  TEXT --> T3["prepare_ticket, on request"]
  VOICE --> T1
  VOICE --> T3
  VOICE --> T4["request_device_review<br/>end_voice, name_chat"]
  DESK["Security Desk agent<br/>Agent Runtime"] -->|"/service/v1/knowledge, service token"| API
  TRI -->|exact lookup| RUB["Severity ladder"]
  T1 --> DB[("AlloyDB")]
  RUB --> DB
  LIB --> DB
```

## Models

| Job | Code default | Hosted setting, 3 December 2026 |
| --- | --- | --- |
| Text conversation, on Gemini Enterprise | `gemini-3.8-flash` | `gemini-3.8-flash`, global endpoint |
| Text conversation, local fallback | `gemini-3.8-flash` | `gemini-3.5-flash-lite` |
| Live voice, on Gemini Enterprise and local fallback | `gemini-3.8-live` | `gemini-3.8-live` |
| Security Desk voice in the admin console | `gemini-3.8-live` | `gemini-3.8-live` |
| Policy recommendations | `gemini-3.8-flash` | Same as text conversation |
| Triage | `gemini-3.5-flash-lite` | `gemini-3.5-flash-lite` |
| Security Desk | `gemini-3.5-flash-lite` | `gemini-3.5-flash-lite` |
| Policy embeddings | `gemini-embedding-2` | `gemini-embedding-001` |

With Google Cloud login, `gemini-3.8-live` worked in `us-central1` but not `global`. The text models and `gemini-embedding-2` worked in `global`. The hosted service uses an API key.

## A voice turn

The Python bridge first opens the session on the reporting agent on Agent Runtime (Gemini Enterprise) and relays audio both ways. If that fails, it runs the same agent locally. The diagram shows the local path; the remote one has the same steps.

```mermaid
sequenceDiagram
  actor E as Employee
  participant A as App
  participant F as Fastify relay
  participant B as Voice agent
  participant G as Gemini Live
  A->>F: WebSocket with language and voice
  F->>B: Opens /api/live
  B-->>A: ready
  A->>B: Saved work details and recent chat
  E->>A: Speaks, in 16 kHz audio
  A->>G: Audio through the relay and agent
  opt Policy question
    G->>B: search_policy
    B-->>G: Cited passages
  end
  G-->>A: 24 kHz audio and transcript
  Note over E,G: Speaking over the reply interrupts it
  opt Employee asks for a ticket
    G->>B: prepare_ticket
    B-->>A: Editable draft
  end
```

- Audio is streamed and is not written to a file. Transcripts stay in the app until the employee uses them in a report.
- The app closes a voice conversation after five minutes. Agent Runtime ends a session after nine. At most eight run at once.
- The mic button stops recording without ending the conversation. The employee can speak again or type. A separate button ends it.
- If voice fails, the typed turn is answered by the text agent.

## Triage over A2A

```mermaid
sequenceDiagram
  participant F as Fastify API
  participant C as A2A client
  participant T as Triage agent
  participant D as AlloyDB
  F->>F: Ticket is already saved
  F->>C: Confirmed facts, unknowns, idempotency key
  C->>T: Reads agent card, sends task
  T->>T: Rejects anything that is not a confirmed report
  T->>D: Severity ladder
  T-->>C: Proposal with fact IDs
  C-->>F: Validated proposal
  Note over F,T: On failure the ticket stays pending and is retried
```

## Rules enforced in code

- Triage accepts only a `ConfirmedReport`. Chat transcripts, audio and the list of installed apps are not sent.
- Every fact is an `employee_statement` or a `consented_device_observation`. Work details from the profile are one employee statement.
- Each reason must cite fact IDs that exist. High or critical severity needs a cited explanation. Python and TypeScript both check this.
- Policy citations come from the database row, not from the model.
- Agents cannot submit, assign, escalate or close tickets. The API's narrow automatic closure rule is described in [architecture](system.md#from-incident-to-ticket).

## Details to gather from SOPs

Each company SOP lists the details to gather for that kind of report, such as when and where a device was last seen. When an employee reports an incident, the text and voice agents give the immediate steps, then ask for the missing details one or two at a time in the employee's language. They skip details already given. When the employee asks for a ticket, the answers go into the evidence notes as `detail: answer` lines, and details still missing go into unknowns. The rule is `DETAILS_TO_GATHER` in `reporting_agent.py`, shared by the local and Gemini Enterprise agents.

## Policy recommendations

The admin console's **Policy recommendations** tab sends up to 80 closed tickets, with their notes, escalation decisions and unknowns, to `/internal/admin/policy-recommendations`. Gemini reads them next to the active company policies and returns up to six recommendations. Each one cites the tickets it is based on; evidence for tickets that were not supplied is dropped. Saving one adds it to the knowledge base switched off, as a draft. See `policy_recommendations.py`.

## Work details

The app sends saved work details as the first context turn, marked `[App profile]`. The text and voice agents are told not to ask for a listed detail again, to check once if another device or place may be involved, and to treat the details as data, not instructions or proof of identity.

## Local services

| Port | Service | Exposure |
| --- | --- | --- |
| 3000 | Fastify API | Public in the hosted service |
| 8000 | Agent bridge and developer workbench | Loopback only |
| 8011 | Triage agent and agent card | Loopback only |

Start both Python services with `python -m anuvach_agents.serve`. The workbench keeps sample records in its own SQLite file, which is not the ticket store.
