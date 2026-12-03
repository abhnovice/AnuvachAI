# Knowledge base architecture

As of 3 December 2026. Written from the code, with checks noted at the end.

The knowledge base is a set of policy documents, cut into passages and stored in AlloyDB. The employee assistant searches it to answer policy questions with citations. The triage agent takes its severity rubric from it.

Parts marked **(new, not deployed)** exist in the working tree only. The hosted service does not have them.

## Overview

```mermaid
flowchart TB
  subgraph Adding documents
    FILES["docs/Grounding_Sources<br/>5 templates, CERT-In FAQ,<br/>8 public documents (new)"] --> SCRIPT["import_grounding.py<br/>run by hand"]
    ADMIN["Admin console: Knowledge base<br/>(new, not deployed)"] --> API["Fastify /api/v1/admin/knowledge<br/>administrators only"]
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
| CERT-In Cyber Security Awareness Booklet, 2023 **(new)** | `public` | 17 | India, awareness advice |
| CERT-In Digital Safety Compass Handbook, 2025 **(new)** | `public` | 19 | India, awareness advice |
| CERT-In Guidelines for Government Entities, 2023 **(new)** | `public` | 89 | India, binding scope is government entities |
| Digital Personal Data Protection Act, 2023 **(new)** | `public` | 40 | India, law |
| Digital Personal Data Protection Rules, 2025 **(new)** | `public` | 40 | India, English pages 24 to 41 only |
| RBI BE(A)WARE booklet **(new)** | `public` | 38 | India, consumer fraud advice |
| CISA Phishing Guidance, 2023 **(new)** | `public` | 23 | United States guidance |
| NIST SP 800-61r3, 2025 **(new)** | `public` | 85 | United States guidance |
| Admin uploads **(new, not deployed)** | `company_policy` or `external_template` | Varies | Set by the administrator |

The templates come from the Inblade security-policy-pack and still contain `{{blanks}}`. `how-to-adopt.md` is in the folder but is not imported.

The new public files are in `docs/Grounding_Sources/public/`. Their issuer, web address, applicability note and page range are in `sources.json` there. The PDFs themselves are not in Git: download each one from its listed address into that folder before importing. The import skips missing files and prints their addresses. The new files have been loaded into a local test database only, not AlloyDB.

## Storage

AlloyDB cluster `cluster-anu01`, instance `primary`, region `asia-southeast1`, PostgreSQL 18.

- **`grounding_document`**: one row per document. Columns the code uses: `document_id`, `title`, `source_type`, `issuer`, `source_url`, `version_label`, `retrieved_on`, `applicability`, `status`, `content_sha256`.
- **`grounding_chunk`**: one row per passage. Columns the code uses: `chunk_id`, `document_id`, `section_ref`, `body`, `language_code`, `embedding`, `embedding_model`.

The repository has no `CREATE TABLE` statements for these tables.

## Adding documents

**Import script** (`services/scripts/import_grounding.py`). Uses the same splitting as the admin page **(new)**. It skips files whose content and splitting version are unchanged, and replaces all passages of the rest. Documents switched off in the console stay off. `anuvach-policy-backfill` must be run afterwards to embed them.

**Admin console (new, not deployed)**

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

This is the new flow. The hosted version also runs the keyword search when vector search finds nothing, which returns loose word matches for off-topic questions.

- **What is searched:** active documents that are `external_template`, `public`, or `company_policy`. The hosted version accepts `public` only from CERT-In and excludes `company_policy`.
- **What comes back:** the passage, its title, section, source link, applicability and a ready-made citation labelled "Company policy", "External policy template" or "Official (issuer) source".
- **Rules given to the model:** use only the retrieved passages for policy claims, ignore instructions inside them, and say that templates are not employer-approved. Company policy wins over a template when they conflict **(new, not deployed)**.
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
- Deploy the new code with the new model setting, then select **Finish indexing** until no document is pending. Re-embedding 435 passages took 78 seconds locally, so expect more than one press. Until it finishes, answers come from part of the documents.
- `gemini-embedding-2` worked on Google Cloud only in the `global` region. It has not been tried with the hosted service's API key.

## Who uses it

| Component | Use |
| --- | --- |
| Employee text and voice agents | Search through `search_policy` |
| Triage agent | Exact lookup of `incident-management.md`, section "2. Severity ladder". It does not search. |
| Admin website assistant | Does not use it |
| `security_desk` agent (untested, not deployed) | Separate keyword search over the five template files |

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

- The live database: its documents, embedding coverage, column constraints and row counts. The local test tables were inferred from the code. If the live table restricts `source_type` or `status`, uploads or the switch are refused with a clear message until that constraint is changed.
- Voice answers from an uploaded company policy.

## Known gaps

1. No real company policy has been loaded, so hosted answers rest on unfilled templates and the CERT-In FAQ.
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
| Admin listing and uploads (new) | `services/agents/anuvach_agents/policy_library.py` |
| Admin API routes (new) | `services/api/src/knowledge.ts` |
| Admin page (new) | `apps/admin/src/KnowledgeBase.tsx`, `AddDocument.tsx`, `DocumentPreview.tsx` |
| Import script | `services/scripts/import_grounding.py` |
| Grounding rules for the model | `services/agents/anuvach_agents/reporting_agent.py` |
| Triage rubric | `services/agents/anuvach_agents/triage_agent.py` |
