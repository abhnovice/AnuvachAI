# Acceptable Use Policy

| | |
|---|---|
| **Owner** | {{HEAD_OF_SECURITY_OR_IT}} |
| **Approved by** | {{EXEC_SPONSOR}} |
| **Version / date** | 1.0 / {{DATE}} |
| **Review cycle** | Annual |
| **Applies to** | Everyone with access to company systems, including contractors |
| **Acknowledgment** | Required at onboarding and on material change |

## 1. Intent

This policy is a contract of mutual trust, not a surveillance charter. It defines the small set of behaviors that put the company or colleagues at real risk. Reasonable personal use of company devices (browsing, personal email) is fine. What follows are the boundaries.

## 2. Accounts and identity

- Use your company identity (SSO) for all work services. Do not sign up for work tools with personal emails — it creates shadow IT that outlives your tenure.
- Never share accounts or credentials, including with teammates and managers. If a tool needs shared access, request a proper solution (shared vault entry or role account) from {{IT_CONTACT}}.
- MFA is mandatory where offered. Do not approve MFA prompts you did not initiate — report them immediately (that's an attack in progress, and reporting it fast is a save, not an embarrassment).

## 3. Devices

- Work on company-managed devices enrolled in {{MDM}}. Requirements enforced by MDM, not by memory: full-disk encryption, screen lock ≤ 10 min, auto-updates on, EDR agent running.
- Personal devices: permitted only for SSO-gated web apps handling Internal-tier data (see Data Classification Policy). No local storage of Confidential/Restricted data, no production access from personal machines.
- Do not disable, pause, or work around security agents. If an agent breaks your workflow, file a ticket — that feedback improves the config for everyone.
- Report lost or stolen devices within 4 hours to {{SECURITY_CONTACT}}. Speed matters far more than blame; there is no penalty for losing a device, only for hiding it.

## 4. Software and services

- Install what you need for work; you have local admin by default *[Stage 2+: admin-by-request]*. Exceptions: no software from untrusted sources, no license-violating (cracked) software, no tools whose purpose is to bypass company security controls.
- New SaaS handling Confidential data or getting an OAuth grant to company data (Google Workspace, GitHub, Slack scopes) requires a vendor review — see the vendor-risk process. Rule of thumb: if it asks for read access to your mailbox or repos, ask first.

## 5. AI and LLM tools

- Approved tools: {{APPROVED_AI_TOOLS}} — approved because they carry a no-training clause and a DPA.
- Into approved tools: up to Confidential data where the tool is on the approved-systems list for that tier. Into anything else: Public and Internal only.
- Never paste credentials, customer personal data in bulk, or security-incident details into any AI tool regardless of approval status.
- AI-generated code follows the same review bar as human code. You own what you merge.

## 6. Data handling

Handle data per the [Data Classification Policy](data-classification.md). The short version everyone must know: customer data stays in production systems; secrets stay in the secrets manager; when in doubt, classify up and ask.

## 7. Prohibited conduct

- Accessing customer data without a task-driven need ("curiosity browsing" of customer records is a fireable offense in most companies, and this one).
- Testing security controls, scanning, or exploiting vulnerabilities outside an authorized program ({{VDP_OR_PENTEST_PROCESS}}).
- Using company resources for crypto-mining, harassment, illegal content, or a competing business.
- Auto-forwarding company mail to personal accounts.

## 8. Monitoring and privacy

The company logs authentication events, endpoint security telemetry, and network/security events on company systems. It does not read personal accounts and does not monitor personal devices beyond the MDM-managed work profile. Monitoring data is accessed for security investigations and legal obligations only, on a need-to-know basis, with access itself logged.

## 9. Departures and enforcement

On departure, return devices and do not retain company data. Violations are handled proportionally — honest mistakes reported early are treated as process feedback; concealment and intentional misuse are treated as disciplinary matters up to termination.
