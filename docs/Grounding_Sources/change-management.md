# Change Management Policy

| | |
|---|---|
| **Owner** | {{HEAD_OF_ENGINEERING}} |
| **Approved by** | {{EXEC_SPONSOR}} |
| **Version / date** | 1.0 / {{DATE}} |
| **Review cycle** | Annual |
| **Applies to** | Production systems: application code, infrastructure, configuration, data schemas, third-party integrations |

## 1. Philosophy

This is change management for a CI/CD organization, not an ITIL change-advisory-board ritual. The control objective auditors actually care about — *no single person can silently change production* — is satisfied by pipeline controls, not by meetings. High deployment frequency and good change control are allies: small changes are safer changes.

## 2. The standard path (covers ~95% of changes)

Every production change flows through version control and CI/CD:

1. Change is proposed as a pull request. **Direct pushes to the default branch are technically blocked** (branch protection / push rules), including for admins.
2. **At least one review** by someone other than the author. Reviewers own checking: intent, blast radius, and that tests cover the risky part. For changes touching auth, crypto, payment flows, or data deletion, a reviewer from {{SECURITY_OWNERS_GROUP}} is required (enforced via CODEOWNERS).
3. **CI gates** must pass and are not bypassable: build, tests, IaC plan, security scanning (secrets, dependencies, container images) per {{CI_CONFIG_LOCATION}}.
4. **Deployment is performed by the pipeline**, from the reviewed artifact, with the deploy event logged (who, what SHA, when, where). Humans do not run `kubectl apply` / `terraform apply` against production from laptops; CI is the only holder of apply credentials.
5. **Infrastructure is code.** Console changes to production infra are prohibited except during incident response, and must be reconciled back into IaC within 2 business days (drift detection alerts on this).

If the pipeline enforces steps 1–4, the PR + CI + deploy log **is** the change record. No separate change ticket is required for standard changes.

## 3. Risk-differentiated handling

| Change class | Examples | Additional requirements |
|---|---|---|
| **Standard** | App code, config, routine IaC | Standard path only |
| **Sensitive** | AuthN/authZ logic, IAM policy, network exposure, DNS, schema migrations with data loss potential, secrets-management changes | Security-owner review; rollback plan stated in the PR description; deploy during staffed hours |
| **Major** | New production environment, database engine migration, changing the IdP, region failover | Written change plan (1 page: steps, rollback, verification, comms), dry-run where feasible, named driver + observer |
| **Emergency** | Incident-driven hotfix | May bypass review *before* merge only with IC approval; retrospective review within 1 business day, tagged `emergency-change` for auditability. Emergency rate is tracked — >5% of changes signals process failure |

## 4. Rollback and verification

- Every Sensitive/Major change must be revertible or have a stated forward-fix plan *before* it ships. "Revert the PR" counts only if the deploy pipeline can actually redeploy the previous artifact quickly.
- Post-deploy verification is the deployer's responsibility: watch the dashboards/alerts for the affected service through the deploy window. Fire-and-forget deploys cause the majority of self-inflicted incidents.
- Schema migrations follow expand–migrate–contract; destructive steps ship at least one release after the code that stops depending on the old schema.

## 5. Third-party and SaaS changes

Changes to production-adjacent SaaS configuration (IdP rules, DNS at the registrar, payment provider settings, Slack/GitHub org settings) are changes too. Where the vendor offers no PR-style flow: two-person rule via a ticket stating intent + a second person confirming, and audit logging enabled at the vendor.

## 6. Segregation of duties — the honest small-company version

With a small team, full author/approver/deployer separation is impossible. The required invariant is narrower and always achievable: **the author of a change cannot be the only human who saw it before production.** Enforced by branch protection requiring a non-author approval plus CI-only deploy credentials. Document this interpretation; auditors accept it when it's enforced technically and consistently.

## 7. Records and audit

Evidence lives where the work happens: PR history, CI run logs, deploy logs, drift-detection reports, `emergency-change` tag search. Retain ≥ 13 months. Quarterly, {{OWNER}} samples 10 production changes and verifies the controls held; misses become action items.
