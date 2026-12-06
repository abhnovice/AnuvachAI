# Anuvach.AI

Anuvach.AI helps employees report suspected social engineering and gives administrators a clear, auditable way to assess and follow up on incidents.

An employee describes a suspicious call or message, reviews the facts, and confirms before submitting. The system creates a ticket, requests an evidence-linked AI assessment, and makes the report available in the administrator queue. Administrators confirm or correct the suggested severity, assign responsibility, and record follow-up decisions. Employees can return to see their report's status.

This repository supports two operating modes: a local SQLite demo and a Firebase-authenticated trial backed by Firestore. It remains a prototype to be used with sample incident data, not a production incident-response system. More diagrams, including the voice, profile and deployment flows, are in [docs/architecture/system.md](docs/architecture/system.md).

## Current capabilities

| Area | What is implemented |
| --- | --- |
| Employee reporting | Flutter Android/iOS app in nine languages. Guided text conversation, attachments, editable draft, explicit confirmation, draft recovery and report history. |
| Voice | Android voice conversation through a Fastify relay to the Employee Reporting agent on Gemini Enterprise (Agent Runtime, Gemini 3.8 Live), with a local fallback. Interruption, a female or male voice, a mic button that stops recording without ending the chat, and a five-minute limit. A conversation never submits a ticket. |
| Employee profile | Name, email, language, assistant voice, **My reports** and sign-out. Department, location, job role and device are given to the assistant and added to reports. The name is not. |
| Device review | Optional, consented Android screen-lock check. It records device configuration, not evidence of compromise. iOS uses manual guidance. |
| Administrator workspace | React dashboard, filtered queue, notifications, ticket journey, website assistant and assessment translation. |
| Knowledge base | Administrators list, search, filter, preview, add and switch off policy documents (PDF, Word, Markdown, text). Twelve sample SOPs, six for gig workers, each listing the details the agent should ask for. |
| Follow-up questions | When an SOP lists details to gather, the agent asks the employee for them and puts the answers in the ticket's evidence notes. |
| Policy recommendations | Admin console tab. Gemini reads closed tickets next to the company policies and suggests changes, each citing its tickets. A person saves a suggestion as a draft, switched off, and turns it on. |
| Severity and root cause | Suggested severity, fact-linked explanation, and a root-cause hypothesis or an explicit evidence gap. |
| Policy grounding | Optional AlloyDB search with source citations. Company policy, public sources and unapproved templates are labelled differently. |
| Security Desk agent | Read-only ADK agent on Agent Runtime, registered in the Gemini Enterprise app `anuvach-security`. Ranks incidents, shows trends and the CERT-In clock, and cites policy for listed security staff. Also reachable by voice from the admin console. |
| Gemini Enterprise | Two agents registered: Security Desk and Employee Reporting. The employee app's voice and typed chat run on Employee Reporting. See [where Gemini Enterprise is used](docs/architecture/gemini-enterprise.md). |
| Human decisions | Confirm or correct severity, assign, note, change status and escalate. Each is audited. |
| Persistence | SQLite locally, Firestore in the hosted trial. |

The local seed contains two initial cases and 48 sample historical scenarios. Re-running it preserves existing administrator edits and does not duplicate fixtures. Dashboard metrics describe the reports in storage; they are not evidence of real security incidents.

## Screenshots

Sample data throughout. [All screenshots](for_submission/screenshots/README.md).

| Report by chat | Cited policy answers | Hindi | Tamil |
| --- | --- | --- | --- |
| ![Report by chat](for_submission/screenshots/employee-app/04-report-by-chat.png) | ![Policy answers](for_submission/screenshots/employee-app/05-policy-answers-with-sources.png) | ![Hindi chat](for_submission/screenshots/employee-app/13-chat-hindi.png) | ![Tamil chat](for_submission/screenshots/employee-app/15-chat-tamil.png) |

![Admin dashboard](for_submission/screenshots/admin-console/01-dashboard.png)

![Report with AI severity suggestion](for_submission/screenshots/admin-console/04-report-detail-ai-severity.png)

## Architecture

```mermaid
flowchart TD
    Mobile["Flutter employee app"]
    Admin["React administrator workspace"]
    Hosting["Firebase Hosting: static admin app and /api routing"]
    Auth["Firebase Authentication"]

    subgraph Backend["Backend container / local processes"]
        API["Fastify API: validation, access, workflow and audit"]
        Bridge["Private Python bridge: text and voice agents, knowledge base, port 8000"]
        Triage["Private ADK triage agent over A2A: port 8011"]
        Proxy["Optional AlloyDB Auth Proxy"]
    end

    Store["Report store: SQLite locally / Firestore in authenticated mode"]
    Gemini["Gemini: text, Live voice, triage and embeddings"]
    Policy["AlloyDB: policy passages and embeddings"]
    Desk["Security Desk agent on Gemini Enterprise, read-only"]
    Rep["Employee Reporting agent on Gemini Enterprise: app voice and chat"]

    Mobile -->|"HTTPS and voice WebSocket, with work details"| API
    Admin -->|"reports and knowledge base via /api"| Hosting
    Hosting --> API
    Mobile -.->|"sign in"| Auth
    Admin -.->|"sign in"| Auth
    API -.->|"verify ID token and allowed UID"| Auth
    API <-->|"reports, reviews and audit"| Store
    API -->|"conversation, voice, translation, triage, knowledge base"| Bridge
    Bridge -->|"confirmed facts via agent card"| Triage
    Bridge --> Gemini
    Triage --> Gemini
    Bridge --> Proxy
    Triage --> Proxy
    Proxy --> Policy
    Desk -->|"reads incidents"| Store
    Desk -->|"policy search with a service token"| API
    Desk --> Gemini
    Bridge -->|"voice and typed turns, local fallback"| Rep
    Rep -->|"policy search with a service token"| API
    Rep --> Gemini
```

**Clients own presentation; the API owns the incident record.** Flutter retains drafts and retry payloads locally. React displays reports and sends versioned review actions. Neither client talks directly to the report database or holds a Gemini credential.

**Fastify is the application boundary.** It validates inputs with Zod, checks access in authenticated mode, separates employee and administrator responses, and writes workflow changes with audit events. Mutations include `expectedVersion`; a stale edit returns HTTP 409 rather than overwriting another change.

**The Python service supplies analysis.** The private bridge handles reporting conversations, voice, translation, and administrator assistance. For triage it discovers the ADK agent through its A2A card and sends confirmed structured facts. Python and TypeScript validate proposal structure and cited fact IDs. Findings remain recommendations; a reported event is not automatically treated as a confirmed compromise.

**Policy retrieval is optional.** With `RAG_ENABLED=true` on the Python service, answers cite passages from company policies, public sources and templates in AlloyDB. Questions use vector search, with English keyword search only when vector search is unavailable. Severity uses an exact lookup of the severity ladder. Citation details come from the database, not the model. See [knowledge base architecture](docs/architecture/knowledge-base.md).

### From report to reviewed severity

1. The employee reviews and explicitly confirms the submitted facts. A retained idempotency key makes a retry safe if acknowledgement is lost.
2. Fastify saves the ticket before attempting triage. Agent outages leave it available with pending triage and retry state.
3. The triage result is stored with evidence references. For older reports without a usable assessment, the admin queue requests one in the background and shows a loading state.
4. Successful historical assessments are saved on the report with an `assessment_completed` audit event. Opening RCA, refreshing the page, or restarting the API can reuse the saved result.
5. **Tick** saves the recommendation as reviewed and displays “Confirmed.” **Cross** opens the report and focuses the severity editor; saving the replacement persists the administrator's choice. Other unconfirmed reports remain available for review.

The initial triage worker can automatically close a submitted, unassigned report only when a grounded Gemini proposal rates it low, supplies a policy rubric, and has no outstanding risks or material questions. The closure is audited. Other reports remain available for human follow-up.

### Storage and access

| Mode                | Selection                                                        | Behaviour                                                                                                   |
| ------------------- | ---------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------- |
| Local demo          | Neither `FIREBASE_PROJECT_ID` nor Cloud Run's `K_SERVICE` is set | SQLite; API access checks are disabled. Keep it on loopback and use sample data.                         |
| Authenticated trial | `FIREBASE_PROJECT_ID` is set, or the API runs on Cloud Run       | Firestore and Firebase ID-token verification. Requires project configuration and two distinct allowed UIDs. |

The current trial deliberately allows **both configured accounts to use both employee and administrator functions**. Employee reads are scoped to the signed-in owner. This is a two-account trial allowlist, not a complete enterprise role model.

SQLite writes report changes and audit events transactionally, with triggers preventing audit updates/deletes through normal SQL. Firestore uses transactions, audit documents, and triage leases. These controls do not make the audit trail tamper-proof against database administrators. The Python workbench's separate scratch SQLite database is not the ticket system of record.

## Repository layout

| Path                              | Purpose                                                                                         |
| --------------------------------- | ----------------------------------------------------------------------------------------------- |
| `apps/mobile`                     | Flutter employee app, Android/iOS projects, and mobile tests                                    |
| `apps/admin`                      | React/TypeScript administrator workspace and UI tests                                           |
| `services/api`                    | Fastify API, access checks, report stores, analytics, and API tests                             |
| `services/agents`                 | Python ADK agents, private bridge/workbench, A2A integration, policy retrieval, and agent tests |
| `services/agents/security_desk`   | Read-only Security Desk agent and its MCP server                                                |
| `services/cloudrun-entrypoint.sh` | Starts the private agent listeners, optional database proxy, and public API                     |
| `services/cloudbuild.yaml`        | Backend container build and Cloud Run deployment configuration                                  |
| `tools`                           | Mobile packaging and supporting utilities                                                       |
| `docs`                            | Detailed contracts, experiments, platform limits, and historical design notes                   |

## Run locally

Use Node/npm compatible with the workspaces; the backend Dockerfile uses Node 22, and recent local validation used Node 26. Agents require Python 3.11 or later. The mobile project requires Dart 3.10.4-compatible Flutter; prior validation used Flutter 3.38.5 and JDK 17. Platform builds additionally require the Android SDK or macOS/Xcode.

### API and admin without agents

From the repository root, with `FIREBASE_PROJECT_ID`, `K_SERVICE`, and `AGENTS_BASE_URL` unset:

```bash
npm ci
npm run seed
npm run dev:api
```

In another terminal:

```bash
LOCAL_API_URL=http://127.0.0.1:3000 npm run dev:admin
```

Open `http://localhost:5173`. The API listens on loopback port 3000; workspace commands use `services/api/anuvach.sqlite` by default. `DB_PATH` overrides the SQLite path.

Reporting and manual administrator actions work without agents. Missing AI analysis is shown explicitly, and severity can be assigned manually. The Vite development proxy otherwise defaults to the configured Cloud Run endpoint, so set `LOCAL_API_URL` when using a local API.

### Add the agent service

From `services/agents`:

```bash
python3 -m venv .venv
.venv/bin/python -m pip install -e '.[rag,test]'
```

Provide `GOOGLE_API_KEY` or `GEMINI_API_KEY` privately to the agent process, through its environment or ignored `services/agents/.env`, then start it:

```bash
.venv/bin/python -m anuvach_agents.serve
```

Restart the API from the repository root with the private bridge configured:

```bash
AGENTS_BASE_URL=http://127.0.0.1:8000 npm run dev:api
```

The bridge listens on port 8000 and the A2A triage agent on 8011. Keep both private. For AlloyDB credentials, proxy setup, source lookup, and embedding backfill, follow the [policy grounding setup](services/agents/README.md#stage-4-policy-grounding). Enable `RAG_ENABLED=true` on the Python process after configuring retrieval.

Model choices are configurable through `REPORTING_TEXT_MODEL`, `REPORTING_LIVE_MODEL`, and `TRIAGE_MODEL`. Checked-in defaults and deployment overrides differ; inspect the agent modules and deployment configuration when changing them. A configured model name does not establish that the account has access to it.

### Mobile app

Prepare Firebase client configuration as described below, then run from `apps/mobile`:

```bash
flutter pub get
flutter run --dart-define-from-file=.env.firebase.json --dart-define=FIREBASE_AUTH_REQUIRED=false --dart-define=API_BASE_URL=http://10.0.2.2:3000
```

| Target                                           | Local `API_BASE_URL`      |
| ------------------------------------------------ | ------------------------- |
| Android emulator                                 | `http://10.0.2.2:3000`    |
| iOS simulator                                    | `http://localhost:3000`   |
| USB Android with `adb reverse tcp:3000 tcp:3000` | `http://127.0.0.1:3000`   |
| Physical device on the same network              | `http://HOST_LAN_IP:3000` |

Use `-d DEVICE_ID` when needed. A LAN device requires the API to bind to `HOST=0.0.0.0` and the host firewall to permit the port; the unauthenticated local mode is for a trusted sample demo only. Mobile authentication defaults to enabled, so the local command explicitly disables it.

## Firebase and hosted configuration

For authenticated admin development or a build hosted outside Firebase Hosting, copy `apps/admin/.env.example` to `apps/admin/.env.local` and fill the `VITE_FIREBASE_*` values. Set `VITE_AUTH_REQUIRED=true` for authenticated development. Production admin builds always require sign-in. Firebase Hosting can provide client configuration at `/__/firebase/init.json` when build-time values are absent.

For mobile, copy `apps/mobile/.env.firebase.example.json` to `apps/mobile/.env.firebase.json` and fill the platform values. Android also needs the matching `apps/mobile/android/app/google-services.json`. Flutter reads the JSON through `--dart-define-from-file`; it does not automatically consume shell environment variables. Keep populated configuration files out of Git and restore them privately in CI. Client configuration is distributed with apps; it must never contain a service-account private key or Gemini credential.

The API's relevant runtime settings are:

| Variable                                      | Purpose                                                                  |
| --------------------------------------------- | ------------------------------------------------------------------------ |
| `FIREBASE_PROJECT_ID`                         | Selects the Firebase project and authenticated Firestore mode            |
| `FIREBASE_EMPLOYEE_UID`, `FIREBASE_ADMIN_UID` | Two distinct trial account UIDs; both receive access to both trial roles |
| `AGENTS_BASE_URL`                             | Private loopback HTTP bridge, normally `http://127.0.0.1:8000`           |
| `ADMIN_ORIGIN`                                | Exact allowed admin origin for cross-origin HTTP requests                |
| `HOST`, `PORT`, `DB_PATH`                     | API listener and local SQLite path                                       |
| `DESK_SERVICE_ACCOUNT`                        | Service account allowed to search the knowledge base. Off when unset     |

Use these names from the implementation: storage is not selected by `STORAGE_BACKEND`, and account access is not selected by email-list variables in the agent example environment file. Local authenticated development needs Application Default Credentials; Cloud Run uses its service account. That identity needs Firestore access and Firebase Auth lookup permissions for token revocation checks.

### Deployment shape

Firebase Hosting serves `apps/admin/dist` and forwards `/api/**` to Cloud Run. Flutter calls the API directly. The backend image bundles Node, the Python agents, and the AlloyDB Auth Proxy. Its entrypoint waits for the private listeners before starting the API. Secrets belong in private runtime configuration or Secret Manager.

`services/cloudbuild.yaml` does not match the live service: `firebase.json`, the Vite proxy, and the mobile packaging default reference `anuvachai-git`, while `services/cloudbuild.yaml` deploys `anuvach-backend`. Confirm the intended service, routing, invocation permissions, Firebase UIDs, and policy configuration together. A push to `main` deploys the website through GitHub Actions and the `anuvachai-git` backend through a Cloud Build trigger. Pull requests only create a Hosting preview. Background triage also needs CPU availability between requests; the Cloud Build configuration disables CPU throttling.

### Android release artifacts

From the repository root:

```bash
npm run build:mobile
adb install -r apps/mobile/build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
```

The script creates release APKs for `arm64-v8a`, `armeabi-v7a`, and `x86_64`, enforcing a 50 MB limit per artifact. It defaults to the configured Cloud Run HTTPS API and enables Firebase authentication for HTTPS. Override `API_BASE_URL` for another backend; HTTP selects the local demo configuration. `FLUTTER_BIN` and `FIREBASE_CONFIG_FILE` override tool/configuration paths. The current APKs use the existing debug signing configuration; release compilation is not production signing. See [packaging details](docs/archive/size-optimization.md).

## Verification

From the repository root:

```bash
npm run check
npm test
npm run build
npm run format:check
```

From `services/agents`, after installing test dependencies:

```bash
.venv/bin/python -m pytest
```

From `apps/mobile`:

```bash
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```

API/UI regressions cover report confirmation, idempotency, workflow changes, access boundaries, automatic queue assessment, severity confirmation/correction, version conflicts, and saved severity across SQLite restarts. The Firestore integration test runs only when `FIRESTORE_EMULATOR_HOST` is configured. Live Gemini and device checks require separate configuration and are not established by passing unit tests.

`npm run test:live` starts a temporary SQLite API on port 3101 and connects Flutter and React host tests over real HTTP. It requires Flutter at `.tooling/flutter/bin/flutter`. It verifies employee submission, administrator update, and employee refresh; it does not run an actual browser or device.

For a manual check: submit a sample report, observe severity loading in the queue, confirm one recommendation with the tick, correct another through the cross/editor, then reload and verify both saved ratings. Restart a local API against the same database to check persistence. Stop the agent service to verify that reporting and manual review remain usable.

## Limits and supporting material

Voice remains an Android preview. On 3 December 2026 `gemini-3.8-live` transcribed one synthesized sentence correctly in each of nine languages; physical-device speech and listening and iOS native validation are not established here. Text fallback remains available. Policy retrieval depends on configured, imported sources and does not establish that an external template is approved for an employer. Agent availability, quotas, latency, and model access remain external dependencies.

Use sample data until deployment access, storage, operational monitoring, retention, and recovery have been evaluated for the intended environment. This README does not claim production readiness or fresh live-deployment verification.

- [Architecture and flowcharts](docs/architecture/system.md)
- [Agent architecture](docs/architecture/agents.md)
- [Knowledge base architecture](docs/architecture/knowledge-base.md)
- [Security Desk agent](docs/architecture/security-desk.md)
- [Agent setup and policy retrieval](services/agents/README.md)
- [API contracts](docs/reference/api-contract.md)
- [Platform limits](docs/reference/platform-limitations.md)
- [Language assessment](docs/testing/language-test-matrix.md)
- [Dashboard metric definitions](docs/reference/dashboard-metrics.md)
- [Experiment and verification history](docs/testing/experiment-log.md)

Documents marked as historical or superseded at the top describe earlier stages.
