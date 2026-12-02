# Anuvach.AI

Anuvach.AI helps employees report suspected social engineering and gives administrators a clear, auditable way to assess and follow up on incidents.

An employee describes a suspicious call or message, reviews the facts, and confirms before submitting. The system creates a ticket, requests an evidence-linked AI assessment, and makes the report available in the administrator queue. Administrators confirm or correct the suggested severity, assign responsibility, and record follow-up decisions. Employees can return to see their report's status.

This repository supports two operating modes: a local SQLite demo and a Firebase-authenticated trial backed by Firestore. It remains a prototype for synthetic incident data, not a production incident-response system. The architecture below describes the checked-in build; it does not certify the current live deployment.

## Current capabilities

| Area                    | What is implemented                                                                                                                                                                                         |
| ----------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Employee reporting      | Flutter Android/iOS app; guided text conversation, editable draft, explicit submission confirmation, draft recovery, and report history. Reporting supports nine text languages.                            |
| Voice                   | Opt-in Android voice preview through a Fastify relay to Gemini Live, with text fallback. A conversation does not submit a ticket automatically.                                                             |
| Device review           | Optional, consented Android secure-screen-lock observation. This records device configuration, not evidence that compromise occurred. iOS uses manual guidance.                                             |
| Administrator workspace | React dashboard, filtered report queue, notifications, ticket journey, report assistant, and assessment translation.                                                                                        |
| Severity and RCA        | Suggested severity, fact-linked explanation, and a root-cause hypothesis or an explicit evidence gap. Missing queue recommendations load without opening the RCA panel.                                     |
| Policy grounding        | Optional AlloyDB retrieval. Citations identify the source section; accompanying text explains its relevance in about 50 words. External templates are labelled as references, not employer-approved policy. |
| Human decisions         | Tick to confirm severity; cross to open the severity editor. Saved reviews take priority over AI recommendations. Assignment, notes, status changes, and escalation decisions are audited.                  |
| Persistence             | Reports, triage, historical assessments, reviewed severity, and audit events use SQLite locally or Firestore in authenticated mode. Saved assessments survive API restarts.                                 |

The local seed contains two initial cases and 48 synthetic historical scenarios. Re-running it preserves existing administrator edits and does not duplicate fixtures. Dashboard metrics describe the reports in storage; they are not evidence of real security incidents.

## Architecture

```mermaid
flowchart TD
    Mobile["Flutter employee app"]
    Admin["React administrator workspace"]
    Hosting["Firebase Hosting: static admin app and /api routing"]
    Auth["Firebase Authentication"]

    subgraph Backend["Backend container / local processes"]
        API["Fastify API: validation, access, workflow and audit"]
        Bridge["Private Python bridge: port 8000"]
        Triage["Private ADK triage agent over A2A: port 8011"]
        Proxy["Optional AlloyDB Auth Proxy"]
    end

    Store["Report store: SQLite locally / Firestore in authenticated mode"]
    Gemini["Gemini: text, triage and Live voice"]
    Policy["AlloyDB: imported policy passages and embeddings"]

    Mobile -->|"HTTPS API / voice WebSocket"| API
    Admin -->|"same-origin /api requests"| Hosting
    Hosting --> API
    Mobile -.->|"sign in"| Auth
    Admin -.->|"sign in"| Auth
    API -.->|"verify ID token and allowed UID"| Auth
    API <-->|"reports, reviews and audit"| Store
    API -->|"reporting, translation, assistant and triage requests"| Bridge
    Bridge -->|"confirmed facts via agent card"| Triage
    Bridge --> Gemini
    Triage --> Gemini
    Bridge --> Proxy
    Triage --> Proxy
    Proxy --> Policy
```

**Clients own presentation; the API owns the incident record.** Flutter retains drafts and retry payloads locally. React displays reports and sends versioned review actions. Neither client talks directly to the report database or holds a Gemini credential.

**Fastify is the application boundary.** It validates inputs with Zod, checks access in authenticated mode, separates employee and administrator responses, and writes workflow changes with audit events. Mutations include `expectedVersion`; a stale edit returns HTTP 409 rather than overwriting another change.

**The Python service supplies analysis.** The private bridge handles reporting conversations, voice, translation, and administrator assistance. For triage it discovers the ADK agent through its A2A card and sends confirmed structured facts. Python and TypeScript validate proposal structure and cited fact IDs. Findings remain recommendations; a reported event is not automatically treated as a confirmed compromise.

**Policy retrieval is optional.** With `RAG_ENABLED=true` on the Python service, policy answers can retrieve imported external templates and official CERT-In sources from AlloyDB. Question answering supports lexical/vector retrieval; severity uses a lexical rubric lookup. Verified citation metadata is attached server-side. Missing retrieval does not justify inventing a policy citation, and the API does not require its own RAG flag to request severity analysis.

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
| Local demo          | Neither `FIREBASE_PROJECT_ID` nor Cloud Run's `K_SERVICE` is set | SQLite; API access checks are disabled. Keep it on loopback and use synthetic data.                         |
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

Use `-d DEVICE_ID` when needed. A LAN device requires the API to bind to `HOST=0.0.0.0` and the host firewall to permit the port; the unauthenticated local mode is for a trusted synthetic demo only. Mobile authentication defaults to enabled, so the local command explicitly disables it.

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

Use these names from the implementation: storage is not selected by `STORAGE_BACKEND`, and account access is not selected by email-list variables in the agent example environment file. Local authenticated development needs Application Default Credentials; Cloud Run uses its service account. That identity needs Firestore access and Firebase Auth lookup permissions for token revocation checks.

### Deployment shape

Firebase Hosting serves `apps/admin/dist` and forwards `/api/**` to Cloud Run. Flutter calls the API directly. The backend image bundles Node, the Python agents, and the AlloyDB Auth Proxy. Its entrypoint waits for the private listeners before starting the API. Secrets belong in private runtime configuration or Secret Manager.

The checked-in deployment files need reconciliation before reusing them: `firebase.json`, the Vite proxy, and the mobile packaging default reference `anuvachai-git`, while `services/cloudbuild.yaml` deploys `anuvach-backend`. Confirm the intended service, routing, invocation permissions, Firebase UIDs, and policy configuration together. GitHub workflows build and deploy/preview Hosting; they do not deploy the backend. Background triage also needs CPU availability between requests; the Cloud Build configuration disables CPU throttling.

### Android release artifacts

From the repository root:

```bash
npm run build:mobile
adb install -r apps/mobile/build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
```

The script creates release APKs for `arm64-v8a`, `armeabi-v7a`, and `x86_64`, enforcing a 50 MB limit per artifact. It defaults to the configured Cloud Run HTTPS API and enables Firebase authentication for HTTPS. Override `API_BASE_URL` for another backend; HTTP selects the local demo configuration. `FLUTTER_BIN` and `FIREBASE_CONFIG_FILE` override tool/configuration paths. The current APKs use the existing debug signing configuration; release compilation is not production signing. See [packaging details](docs/size-optimization.md).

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

For a manual check: submit a synthetic report, observe severity loading in the queue, confirm one recommendation with the tick, correct another through the cross/editor, then reload and verify both saved ratings. Restart a local API against the same database to check persistence. Stop the agent service to verify that reporting and manual review remain usable.

## Limits and supporting material

Voice remains an Android preview. Earlier verification covered synthesized English speech, emulator audio, and the API relay; physical-device speech/listening and iOS native validation are not established here. Text fallback remains available. Policy retrieval depends on configured, imported sources and does not establish that an external template is approved for an employer. Agent availability, quotas, latency, and model access remain external dependencies.

Use synthetic data until deployment access, storage, operational monitoring, retention, and recovery have been evaluated for the intended environment. This README does not claim production readiness or fresh live-deployment verification.

- [Agent setup and policy retrieval](services/agents/README.md)
- [API contracts](docs/api-contract.md)
- [Platform limits](docs/platform-limitations.md)
- [Language assessment](docs/language-test-matrix.md)
- [Dashboard metric definitions](docs/dashboard-metrics.md)
- [Experiment and verification history](docs/experiment-log.md)

Older design documents describe earlier stages; use the implementation and this overview for the current storage, authentication, and severity workflow.
