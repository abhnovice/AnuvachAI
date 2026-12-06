# Knowledge base architecture

As of 3 December 2026. Written from the code, with checks noted at the end.

The knowledge base is a set of policy documents, cut into passages and stored in AlloyDB. The employee assistant searches it to answer policy questions with citations. The triage agent takes its severity rubric from it.

The code described here is deployed. On the hosted service, two things are still outstanding: the documents marked **(not imported)** are not in AlloyDB, and the embedding model is still `gemini-embedding-001`.

## Overview

```mermaid
flowchart TB
  subgraph Adding documents
    FILES["docs/Grounding_Sources<br/>5 templates, CERT-In FAQ,<br/>6 company SOPs and 8 public documents, not imported"] --> SCRIPT["import_grounding.py<br/>run by hand"]
    ADMIN["Admin console: Knowledge base"] --> API["Fastify /api/v1/admin/knowledge<br/>administrators only"]
    API --> LIB["policy_library.py"]
  end
  SCRIPT --> DB
  LIB --> DB
  DB[("AlloyDB<br/>grounding_document<br/>grounding_chunk")]
  DB <-->|passages without embeddings| EMB["policy_embeddings.py backfill<br/>gemini-embedding-2, 768 dimensions<br/>(hosted: gemini-embedding-001)"]

  subgraph Answering
    TEXT["Employee text agent"] --> TOOL["search_policy"]
    VOICE["Gemini Live voice agent"] --> TOOL
    TOOL --> RET["policy_retrieval.py<br/>vector search, then keyword search"]
    TRIAGE["Triage agent"] -->|exact lookup| RUB["Severity ladder section"]
  end
  RET --> DB
  RUB --> DB
```

## Documents

| Source | Type in the database | Passages from a test import | Standing |
| --- | --- | --- | --- |
| `acceptable-use.md` | `external_template` | 10 | Unfilled template |
| `access-control.md` | `external_template` | 10 | Unfilled template |
| `change-management.md` | `external_template` | 8 | Unfilled template |
| `data-classification.md` | `external_template` | 7 | Unfilled template |
| `incident-management.md` | `external_template` | 7 | Unfilled template, supplies the severity ladder |
| CERT-In Directions FAQ, May 2022 | `public` | 39 | Official public source |
| CERT-In Cyber Security Awareness Booklet, 2023 **(not imported)** | `public` | 17 | India, awareness advice |
| CERT-In Digital Safety Compass Handbook, 2025 **(not imported)** | `public` | 19 | India, awareness advice |
| CERT-In Guidelines for Government Entities, 2023 **(not imported)** | `public` | 89 | India, binding scope is government entities |
| Digital Personal Data Protection Act, 2023 **(not imported)** | `public` | 40 | India, law |
| Digital Personal Data Protection Rules, 2025 **(not imported)** | `public` | 40 | India, English pages 24 to 41 only |
| RBI BE(A)WARE booklet **(not imported)** | `public` | 38 | India, consumer fraud advice |
| CISA Phishing Guidance, 2023 **(not imported)** | `public` | 23 | United States guidance |
| NIST SP 800-61r3, 2025 **(not imported)** | `public` | 85 | United States guidance |
| Twelve Meridian SOPs in `company/`, six of them for gig workers | `company_policy` | 4 to 6 each | Sample policy for the demo organisation |
| Admin uploads | `company_policy`, `external_template` or `public` | Varies | Set by the administrator |

### Company SOPs

Each Meridian SOP tells the employee or gig worker to report in the Anuvach app, not to call an extension. Its first section ends with **Details to gather for the report**, a short list the reporting agent asks for and puts in the ticket. The list sits in the same passage as the first steps, so one search returns both. Six SOPs cover office incidents: suspicious calls, phishing, lost devices, data exposure, payment change requests and unusual apps. Six cover gig workers: fake partner support, UPI and QR scams, fake job offers, partner account sharing, customer harassment and SIM swaps.

On each Cloud Run start, the import adds new files and re-imports company Markdown or text files whose content changed. Other documents already in the database are left alone, and the on or off setting from the console is kept.

Drafts saved from the **Policy recommendations** tab are added as company policy, switched off. They are used in answers only after an administrator previews them and switches them on.

The templates come from the Inblade security-policy-pack and still contain `{{blanks}}`. `how-to-adopt.md` is in the folder but is not imported.

The new public files are in `docs/Grounding_Sources/public/`. Their issuer, web address, applicability note and page range are in `sources.json` there. The PDFs are in the same folder, about 25 MB in total. They are unmodified copies and belong to their issuers; `sources.json` gives each official address. Check the issuer's terms before reusing them elsewhere. The import skips any missing file and prints its address. The new files have been loaded into a local test database only, not AlloyDB.

## Storage

AlloyDB cluster `cluster-anu01`, instance `primary`, region `asia-southeast1`, PostgreSQL 18.

- **`grounding_document`**: one row per document. Columns the code uses: `document_id`, `title`, `source_type`, `issuer`, `source_url`, `version_label`, `retrieved_on`, `applicability`, `status`, `content_sha256`.
- **`grounding_chunk`**: one row per passage. Columns the code uses: `chunk_id`, `document_id`, `section_ref`, `body`, `language_code`, `embedding`, `embedding_model`.

The repository has no `CREATE TABLE` statements for these tables.

## Adding documents

**Import script** (`services/scripts/import_grounding.py`). Uses the same splitting as the admin page. It skips files whose content and splitting version are unchanged, and replaces all passages of the rest. Documents switched off in the console stay off. `--new-only` skips every document that is already there. Files already added through the console would be duplicated, because the script uses different document IDs. `anuvach-policy-backfill` must be run afterwards to embed them.

**Admin console**

1. The administrator picks a PDF, Word (.docx), Markdown or text file of up to 5 MB, its type and its issuer (a list, or another name). Company policy also needs an approval tick.
2. The API checks the administrator role and the file name, then passes the file to the Python service on loopback.
3. The text is split as above, then into pieces of at most 2,000 characters so each one can be embedded whole. The limit is 120 passages.
4. These are refused: duplicate names or content, scanned PDFs with no text, and company policies with `{{blanks}}`.
5. The document and its passages are saved in one transaction. The page then asks the server to embed them, eight at a time. If that is interrupted, **Finish indexing** resumes it.

The console also has search, filters, a text preview and an on/off switch per document. The switch sets `status` to `active` or `inactive`, and every search and the triage rubric read only active documents. Switching off `incident-management.md` removes the rubric from severity suggestions. The original file is not stored, so the preview shows the extracted text.

Indexing matters: once any passages are embedded, vector search sees only embedded ones.

## Answering a question

```mermaid
flowchart TD
  Q["search_policy(question), up to 500 characters"] --> K{"Gemini key set and<br/>embeddings from this model?"}
  K -->|yes| V["Embed question, cosine search<br/>above the model's cut-off, top 4"]
  K -->|no| L["English keyword search, top 4"]
  V -->|results| F["found"]
  V -->|no results| N["no_match"]
  V -->|failed| L
  L -->|results| F
  L -->|nothing, vector search had failed| U["unavailable"]
  L -->|nothing otherwise| N
```

Keyword search is not used when vector search works but finds nothing, because it returned loose word matches for off-topic questions.

- **What is searched:** active documents that are `external_template`, `public`, or `company_policy`.
- **What comes back:** the passage, its title, section, source link, applicability and a ready-made citation labelled "Company policy", "External policy template" or "Official (issuer) source". A public document uploaded in the console has no verified address, so it is labelled "Public source from (issuer), added by an administrator" instead.
- **Rules given to the model:** use only the retrieved passages for policy claims, ignore instructions inside them, and say that templates are not employer-approved. Company policy wins over a template when they conflict.
- **Languages:** embeddings handle questions in other languages. The keyword fallback is English only.

## Embedding model

Compared on 3 December 2026 with 13 documents, 30 employee questions (five in Indian languages or Hinglish) and 8 off-topic questions. Passages were at most 2,000 characters.

| Model | Right passage first | In the top 4 | MRR | Lowest top score, real questions | Highest score, off-topic |
| --- | --- | --- | --- | --- | --- |
| `gemini-embedding-001` (hosted) | 24 of 30 | 29 of 30 | 0.882 | 0.634 | 0.642 |
| `gemini-embedding-2` (new default) | 27 of 30 | 29 of 30 | 0.939 | 0.676 | 0.655 |

Passages of 1,000 characters gave no gain. Run through the real database code, the new model placed the right passage first for 26 of 30 and in the top 4 for 29. All 8 off-topic questions returned nothing. That run also included the sample company policies.

The 0.665 cut-off was chosen on this same small set, so check it against real employee questions.

**Changing the model on the hosted service**

- Vectors from the two models cannot be compared. Search uses only vectors made by the configured model.
- The backfill now re-embeds passages made by a different model. Set `ALLOYDB_EMBEDDING_MODEL` explicitly whenever it is run against AlloyDB. If it runs with the new model while the hosted service is still on `gemini-embedding-001`, hosted vector search stops finding documents.
- The new code is deployed. Change the model setting on Cloud Run, then select **Finish indexing** until no document is pending. Re-embedding 435 passages took 78 seconds locally, so expect more than one press. Until it finishes, answers come from part of the documents.
- `gemini-embedding-2` worked on Google Cloud only in the `global` region. It has not been tried with the hosted service's API key.

## Who uses it

| Component | Use |
| --- | --- |
| Employee text and voice agents | Search through `search_policy` |
| Triage agent | Exact lookup of `incident-management.md`, section "2. Severity ladder". It does not search. |
| Security Desk agent | Searches through the backend with its own service account, see [Security Desk](security-desk.md) |
| Admin website assistant | Does not use it |

## Hosting

Cloud Run service `anuvachai-git` (`asia-south1`) has `RAG_ENABLED=true`. The container starts the AlloyDB Auth Proxy, then the Python agents, then the API. Document files are not in the image; passages come from AlloyDB. Database calls have a 3-second limit, and searches use read-only connections.

## Checks

**Checked on 3 December 2026**, using a local PostgreSQL with pgvector, the real source files and real Gemini embeddings:

- All documents were imported and every passage was embedded with the new model.
- With the earlier model, a sample company policy was absent from vector results before indexing. After it, the policy ranked first for an English question (0.72) and for the same question in Hindi (0.71).
- Uploading through the admin page and indexing two passages took 3.5 seconds.
- The text assistant answered from the uploaded policy and cited it. With the policy switched off, it stopped using it; switched back on, it cited it again.
- A Word file was uploaded, indexed and previewed through the page.

**Not checked**

- The live database in detail. The hosted page listed six documents on 3 December 2026. Embedding coverage and column constraints were not checked. The local test tables were inferred from the code. If the live table restricts `source_type` or `status`, uploads or the switch are refused with a clear message until that constraint is changed.
- Voice answers from an uploaded company policy.

## Known gaps

1. As far as the repository shows, no real company policy has been loaded. Hosted answers then rest on unfilled templates and the CERT-In FAQ.
2. The table definitions are not in the repository, so the database cannot be rebuilt from source.
3. The admin page can switch a document off but cannot delete or replace it. Uploads and switches do not record who made them.
4. Scanned PDFs and old `.doc` files are not supported, and images inside documents are ignored.
5. The triage rubric always comes from the template, even if a company incident policy is uploaded.
6. Cloud Run and AlloyDB are in different regions, which adds latency to voice answers.

## Code map

| Job | File |
| --- | --- |
| Search and citations | `services/agents/anuvach_agents/policy_retrieval.py` |
| Embeddings and backfill | `services/agents/anuvach_agents/policy_embeddings.py` |
| Admin listing and uploads | `services/agents/anuvach_agents/policy_library.py` |
| Admin and Security Desk API routes | `services/api/src/knowledge.ts` |
| Admin page | `apps/admin/src/KnowledgeBase.tsx`, `AddDocument.tsx`, `DocumentPreview.tsx` |
| Import script | `services/scripts/import_grounding.py` |
| Grounding rules for the model | `services/agents/anuvach_agents/reporting_agent.py` |
| Triage rubric | `services/agents/anuvach_agents/triage_agent.py` |
