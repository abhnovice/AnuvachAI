# Architecture

As of 6 December 2026. This page describes the code on `main`. Related pages: [agents](agents.md), [knowledge base](knowledge-base.md), [API](../reference/api-contract.md), [Security Desk](security-desk.md), [where Gemini Enterprise is used](gemini-enterprise.md).

## System

```mermaid
flowchart TB
  subgraph Clients
    APP["Flutter employee app<br/>text, voice, reports, profile"]
    WEB["React admin console<br/>dashboard, queue, knowledge base,<br/>policy recommendations"]
  end
  AUTH["Firebase Authentication"]
  HOST["Firebase Hosting<br/>static site, forwards /api"]

  subgraph Run["One Cloud Run container, asia-south1"]
    API["Fastify API<br/>validation, access, workflow, audit"]
    BRIDGE["Python agent bridge, port 8000<br/>text, voice, translation, knowledge base"]
    TRIAGE["Triage agent over A2A, port 8011"]
    PROXY["AlloyDB Auth Proxy"]
  end

  FS[("Firestore<br/>reports and audit")]
  ALLOY[("AlloyDB<br/>policy passages and embeddings")]
  GEM["Gemini<br/>text, Live voice, triage, embeddings"]
  RC["Firebase Remote Config<br/>translation overrides"]
  subgraph GE["Gemini Enterprise app anuvach-security, Agent Runtime us-central1"]
    DESK["Security Desk agent<br/>read-only"]
    REP["Employee Reporting agent<br/>Gemini 3.8 Live and Flash"]
  end

  APP -->|HTTPS and voice WebSocket| API
  WEB --> HOST --> API
  APP -.->|sign in| AUTH
  WEB -.->|sign in| AUTH
  API -.->|verify token and allowed UID| AUTH
  APP -.-> RC
  WEB -.-> RC
  API <--> FS
  API -->|loopback| BRIDGE
  BRIDGE -->|confirmed report| TRIAGE
  BRIDGE --> GEM
  TRIAGE --> GEM
  BRIDGE --> PROXY
  TRIAGE --> PROXY
  PROXY --> ALLOY
  DESK -->|reads reports| FS
  DESK -->|policy search, service token| API
  DESK --> GEM
  BRIDGE -->|"app voice and typed turns, first"| REP
  REP -->|policy search, service token| API
```

Voice from the app goes through the Fastify API, then the agent bridge, then the Employee Reporting agent on Gemini Enterprise, which talks to Gemini Live. If Agent Runtime cannot be reached, the bridge runs the same agent locally. Typed chat takes the same route. No client holds a Gemini credential or talks to a database.

Locally, SQLite replaces Firestore and sign-in is off.

## From incident to ticket

```mermaid
sequenceDiagram
  actor E as Employee
  participant A as Employee app
  participant F as Fastify API
  participant B as Agent bridge
  participant T as Triage agent
  actor S as Administrator
  E->>A: Describes the incident by voice or text
  A->>F: Turn, recent chat, saved work details
  F->>B: Validated turn
  B-->>A: Reply, open questions, optional draft
  E->>A: Reviews the exact facts and confirms
  A->>F: POST /reports with an idempotency key
  F->>F: Saves ticket and audit event
  F-->>A: Ticket ID
  F->>B: Confirmed facts
  B->>T: A2A task
  T-->>F: Suggested type, severity, team, cited facts
  S->>F: Confirms or corrects, assigns, closes
  A->>F: Employee checks status
```

- Nothing is submitted until the employee confirms the reviewed facts. Editing cancels the confirmation.
- The idempotency key makes a retry safe, so a lost reply does not create a second ticket.
- If the agents are down, the ticket is still saved and triage is retried.
- AI results are suggestions. One exception: a submitted, unassigned report can close automatically when Gemini rates it low against the severity rubric and no risk or question is outstanding. The closure is audited.

## Employee profile

```mermaid
flowchart LR
  P["Profile page"] -->|name| L[("This device only<br/>one profile per account")]
  P -->|department, location,<br/>job role, device| L
  L -->|work details, not name| C["First context turn<br/>text and voice assistants"]
  L -->|work details, not name| R["Review screen"]
  R -->|employee confirms| K["Ticket: facts.workDetails"]
  K --> Q["Admin ticket view"]
  K --> T["Triage: one employee statement"]
```

- The profile icon in the app bar opens name, email, work details, language, assistant voice, **My reports** and **Sign out**. Sign-out appears only when the app uses Firebase sign-in.
- The profile is stored in app preferences on the device and is not encrypted. There is no server copy except the work details inside submitted reports.
- Details are captured when the employee opens the review screen. Later profile changes do not alter earlier reports.
- The triage agent is told that work details are background, not evidence, and must not change severity. See the [measurement](../testing/experiment-log.md#employee-profile-3-december-2026).
- Report drafts are also kept per account, so signing out does not show one person's draft to the next.

## Who owns what

| Part | Responsibility |
| --- | --- |
| Employee app | Drafts, chat history, profile, retry payloads, consent |
| Admin console | Display and versioned review actions |
| Fastify API | Input validation (Zod), access, ticket lifecycle, audit, voice relay |
| Python agents | Conversation, translation, policy search, triage, knowledge base |
| Security Desk agent | Read-only questions from security staff, hosted separately |
| Firestore or SQLite | Reports, assessments, audit events |
| AlloyDB | Policy documents, passages and embeddings |

Each change to a ticket carries the version the administrator saw. A stale change returns 409. Audit events are written in the same transaction as the change. They are append-only at application level, not tamper-proof against a database owner.

## Access

- In the hosted trial, the API verifies a Firebase ID token and accepts two configured accounts. Both currently have employee and administrator access.
- Employee reads are limited to the signed-in owner. Employee responses leave out notes, audit and AI assessment.
- The Security Desk agent uses its own service account on `/service/v1/knowledge`. See [Security Desk](security-desk.md#access).
- With sign-in off (local mode), anyone who can reach the API can do anything. Keep it on loopback with sample data.

## Deployment

```mermaid
flowchart LR
  PUSH["Push to main"] --> GH["GitHub Actions<br/>build admin site"]
  PUSH --> CB["Cloud Build trigger<br/>build container"]
  GH --> FH["Firebase Hosting<br/>anuvachai.web.app"]
  CB --> CR["Cloud Run<br/>anuvachai-git"]
  PR["Pull request"] --> PV["Hosting preview only"]
  ADK["adk deploy agent_engine"] --> AR["Agent Runtime<br/>Security Desk, by hand"]
  RDEP["python -m reporting_runtime.deploy"] --> AR2["Agent Runtime<br/>Employee Reporting, by hand"]
  APK["npm run build:mobile"] --> PHONE["Android APK, installed by hand"]
```

A push to `main` updates the live website and backend together. It also imports new or changed company SOPs. It does not update installed phones, update either agent on Gemini Enterprise or change Cloud Run settings. `services/cloudbuild.yaml` targets a different service, `anuvach-backend`, and is not what serves the live site.

## Before real employee data

Separate employee and administrator roles, encrypted on-device storage, retention and deletion rules, rate limits, pagination, audit export, protected backups, and native review of translations.
