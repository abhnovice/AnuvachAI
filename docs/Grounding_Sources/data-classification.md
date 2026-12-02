# Data Classification Policy

| | |
|---|---|
| **Owner** | {{HEAD_OF_SECURITY_OR_CTO}} |
| **Approved by** | {{EXEC_SPONSOR}} |
| **Version / date** | 1.0 / {{DATE}} |
| **Review cycle** | Annual |
| **Applies to** | All data created, received, processed, or stored by the company |

## 1. Purpose

Classification exists so that engineers can make handling decisions in seconds without asking security. Four tiers, memorable names, and a handling matrix — nothing more. If a scheme needs training to memorize, it will be ignored.

## 2. Classification tiers

| Tier | Name | Definition | Examples | Blast radius if leaked |
|---|---|---|---|---|
| 1 | **Public** | Approved for external release | Marketing site, published docs, open-source code, job posts | None — already public |
| 2 | **Internal** | Non-sensitive business information; leak is embarrassing, not damaging | Wiki pages, most Slack, sprint boards, internal metrics dashboards | Reputational annoyance |
| 3 | **Confidential** | Business-sensitive or personal data; leak causes real financial, legal, or competitive harm | Customer PII, contracts, source code of proprietary services, financials, employee data, vendor pricing | Contract breach, regulatory exposure (GDPR et al.), lost deals |
| 4 | **Restricted** | Data whose compromise is an existential or severe event | Production credentials/secrets, encryption keys, payment card data, health data, security incident details pre-disclosure, M&A material | Company-threatening: mass breach, legal liability, market impact |

**Default rule:** anything not explicitly classified is **Internal**. Anything containing customer personal data is at least **Confidential**. Secrets are always **Restricted** — a leaked credential is a leak of everything it protects.

## 3. Handling matrix

| Handling requirement | Public | Internal | Confidential | Restricted |
|---|---|---|---|---|
| Labeling required | No | No | Yes (doc header / repo README / bucket tag) | Yes, always |
| Storage — approved locations | Anywhere | Company-managed SaaS & cloud | Approved systems list only ({{LIST_LOCATION}}) | Named systems only; secrets exclusively in {{SECRETS_MANAGER}} |
| Encryption at rest | — | Provider default | Required (managed keys OK) | Required, customer-managed / dedicated keys where supported |
| Encryption in transit | — | TLS | TLS ≥ 1.2, no exceptions | TLS ≥ 1.2 + mutual auth for service-to-service where feasible |
| Access model | Open | All staff | Need-to-know groups, reviewed quarterly | Named individuals / service accounts; JIT elevation preferred |
| Sharing externally | Freely | Case-by-case, no bulk export | NDA + owner approval; expiring links only | Prohibited without exec + security approval |
| Personal devices | OK | Managed browser session OK | Prohibited to store locally | Prohibited entirely |
| Messaging tools (Slack etc.) | OK | OK | Avoid; link to the system of record instead | Prohibited (secrets in Slack = incident, see Incident Management) |
| AI / LLM tools | OK | Approved tools only | Approved tools with no-training guarantee + DPA only | Prohibited |
| Non-production environments | OK | OK | Prohibited raw; masked/synthetic data only | Prohibited |
| Backups | — | Standard | Encrypted, access-controlled, tested restores | Encrypted, separate key domain, restore-tested quarterly |
| Retention & disposal | — | Delete when obsolete | Per retention schedule {{SCHEDULE_LOCATION}}; crypto-erase or provider deletion on expiry | Minimal retention; deletion evidenced in a ticket |
| Logging of access | — | — | Access logs retained ≥ 90 days | Access logs retained ≥ 1 year, alerting on anomalous access |

## 4. Roles

- **Data owner** — the team lead whose team produces or ingests the data; assigns the tier, approves access and external sharing.
- **Every employee** — handles data per this matrix and reports suspected mishandling (which is a *good* thing to report, not a punishable one — see Incident Management, blameless principle).

## 5. Practical rules that prevent 90% of incidents

1. Production customer data never leaves production. Debugging needs data? Mask it, sample it, or reproduce synthetically.
2. No secrets in code, tickets, chat, or CI logs. Pre-commit scanning and CI secret detection are mandatory controls, not suggestions.
3. Spreadsheet exports of Confidential data are where governance goes to die. Export requires owner approval and an expiry date for the file.
4. When in doubt between two tiers, pick the higher one. The cost asymmetry is enormous.

## 6. Exceptions

Same mechanism as the Access Control Policy: justification, compensating control, expiry ≤ 12 months, owner approval, tracked in the risk register.
