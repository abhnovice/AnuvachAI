# Access Control Policy

| | |
|---|---|
| **Owner** | {{HEAD_OF_SECURITY_OR_CTO}} |
| **Approved by** | {{EXEC_SPONSOR}} |
| **Version / date** | 1.0 / {{DATE}} |
| **Review cycle** | Annual, or after any Sev-1 incident involving credentials |
| **Applies to** | All employees, contractors, and service accounts across all systems |

## 1. Principles

1. **Least privilege by default.** Access is granted to perform a defined job function, not "in case it's needed."
2. **Identity is centralized.** One identity provider (IdP) is the source of truth: {{IDP, e.g. Google Workspace / Okta / Entra ID}}. Systems that cannot federate to the IdP require a documented exception.
3. **Access is a lifecycle, not an event.** Every grant has a join, a review, and a leave path.
4. **Humans and machines are separated.** Service accounts are never used interactively; humans never share credentials.

## 2. Identity lifecycle

### 2.1 Joiner
- Accounts are created only from an HR/hiring trigger (ticket or HRIS webhook), never ad hoc.
- Baseline access is defined per role in an **access matrix** (`role → systems → permission level`) maintained by {{OWNER}}. New roles must be added to the matrix before first use.
- MFA must be enrolled before any production or customer-data access is granted. Phishing-resistant MFA (FIDO2/passkeys) is required for admin roles; TOTP is the floor for everyone else. SMS is not an accepted factor.

### 2.2 Mover
- Role changes trigger a re-baseline: access is reset to the new role's matrix entry, not accumulated on top of the old one. Accumulated access is the single most common audit finding — treat movers like joiners.

### 2.3 Leaver
- IdP account is suspended **within 4 business hours** of termination effective time; for involuntary terminations, before or at the moment of notification.
- A leaver checklist covers: IdP, VPN/zero-trust client, cloud consoles, VCS, CI/CD, secrets manager, SaaS admin panels not behind SSO, API keys and PATs created by the user, and shared credentials the user knew (which must be rotated).
- Offboarding completion is recorded in a ticket; the ticket is the audit evidence.

## 3. Authentication requirements

| Context | Requirement |
|---|---|
| All SSO-capable apps | SSO enforced; local passwords disabled where the vendor allows |
| Admin / privileged accounts | Phishing-resistant MFA (FIDO2), separate from daily-driver account where the platform supports it |
| Production infrastructure | Access via SSO-federated, short-lived credentials (e.g. cloud IAM roles, SSH certificates). Static SSH keys and long-lived cloud keys are prohibited for humans |
| Service accounts | Scoped per service, credentials in the secrets manager, rotated at most every 12 months or on personnel change; prefer workload identity (OIDC federation) over static keys |
| Break-glass accounts | Maximum 2, stored in the secrets manager with alerting on use, tested quarterly |

Passwords, where unavoidable: minimum 16 characters, no composition rules, no scheduled rotation (rotate on compromise), checked against known-breached lists, stored only in the approved password manager: {{PASSWORD_MANAGER}}.

## 4. Authorization

- Production access levels: **read-only** (default for engineers), **operator** (deploy/restart, no data access), **admin** (granted per team need, reviewed quarterly).
- Direct access to production databases containing customer data is restricted to {{ROLE, e.g. on-call SRE}} and must go through an audited path (bastion with session logging, or a query gateway). Ad-hoc `psql` from laptops to production is prohibited.
- *[Stage 2+]* Privileged access is time-bound: elevation via just-in-time tooling (e.g. cloud IAM temporary elevation, PAM tool) with auto-expiry ≤ 8 hours.

## 5. Access reviews

- **Quarterly:** all privileged access (cloud admin, VCS org admin, IdP super-admin, production DB, secrets manager). Reviewer is the resource owner, not the security team. Output: a recorded decision per grant — *keep / reduce / revoke* — with revocations executed within 5 business days.
- **Annually:** full user-access review across systems in the access matrix.
- *[Stage 1: acceptable to review only cloud + IdP + VCS quarterly and skip the annual full review; document that choice.]*

## 6. Exceptions

Exceptions require: business justification, compensating control, expiry date (≤ 12 months), and approval by the policy owner. Exceptions are tracked in {{RISK_REGISTER_LOCATION}} and re-approved at expiry — silent renewal is not permitted.

## 7. Enforcement hooks (non-normative, but do them)

- IdP: enforce MFA at the tenant level; alert on new super-admin grants.
- Cloud: SCP/org-policy denying IAM user key creation; alert on root/owner login.
- VCS: SSO-enforced org, branch protection as per the Change Management Policy.
- A recurring calendar item is not a control. Automate review kickoff via ticketing.
