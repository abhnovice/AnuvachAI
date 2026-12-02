# Security Incident Management Policy

| | |
|---|---|
| **Owner** | {{HEAD_OF_SECURITY}} |
| **Approved by** | {{EXEC_SPONSOR}} |
| **Version / date** | 1.0 / {{DATE}} |
| **Review cycle** | Annual + after every Sev-1/Sev-2 incident |
| **Applies to** | All security incidents; integrates with the ops incident process |

## 1. Definitions

- **Security event** — an observation that *may* have security relevance (alert, anomaly, report). Hundreds per week is normal.
- **Security incident** — a confirmed or strongly suspected compromise of confidentiality, integrity, or availability caused by an adversarial or policy-violating action: credential compromise, malware, data exposure, unauthorized access, secret committed to a repo.
- Availability incidents without a security cause stay in the ops incident process; a single incident can be both.

## 2. Severity ladder

| Sev | Definition | Examples | Response |
|---|---|---|---|
| **Sev-1** | Confirmed breach of Restricted data, active attacker in production, or company-threatening impact | Customer-data exfiltration, ransomware, compromised cloud org admin | Page IC immediately, 24/7 response, exec + legal engaged within 1 hour |
| **Sev-2** | Confirmed compromise with contained or unclear blast radius | Compromised employee account (MFA held), secret leaked publicly and rotated, malware on one endpoint | Respond within 1 hour during on-call coverage; IC assigned |
| **Sev-3** | Policy violation or exposure with no evidence of exploitation | Secret in a private repo, Confidential doc shared too broadly, lost encrypted laptop | Next business day; tracked to closure in {{TICKETING}} |
| **Sev-4** | Suspicious but unconfirmed; needs triage | Phishing report, odd login alert | Triage within 1 business day; most are closed as events |

Severity is set by the first responder and can only be lowered by the Incident Commander. When unsure between two levels, pick the higher — de-escalating is cheap, late escalation is not.

## 3. Roles

- **Incident Commander (IC)** — owns coordination and decisions; explicitly not the person typing remediation commands. For Sev-1/2 the IC is drawn from {{IC_ROSTER}}.
- **Responders** — hands-on-keyboard investigation and remediation.
- **Comms lead** *(Sev-1, large Sev-2)* — single voice for internal updates and drafts for external ones. Nobody else communicates externally about the incident.
- **Legal/exec** — engaged for any incident touching personal data, contracts, or disclosure duties.

## 4. Response phases

1. **Detect & report.** Anyone can declare an incident via {{REPORT_CHANNEL, e.g. #security-incidents or the page alias}}. **Blameless reporting is absolute:** the person who clicked the link or pushed the secret and reports it immediately has done the right thing. Concealment, not the mistake, is the punishable act.
2. **Triage.** Confirm, set severity, open the incident channel `#inc-YYYYMMDD-short-name`, start the timeline doc immediately — reconstructed timelines are always wrong.
3. **Contain.** Default containment moves, pre-authorized without further approval: suspend the affected identity, rotate the credential, isolate the endpoint via EDR, revoke sessions/tokens, block the egress. Preserve evidence *before* destroying state (snapshot before rebuild) whenever it doesn't extend attacker dwell time.
4. **Eradicate & recover.** Remove the access path and its siblings (one leaked key usually means one leaky pattern), restore service, raise monitoring on the affected surface for 30 days.
5. **Notify.** Legal owns the determination of regulatory duties (e.g. GDPR 72-hour supervisory notification) and contractual duties (customer breach-notification clauses — often 24–72 h; keep an inventory at {{CONTRACT_CLAUSE_INVENTORY}}). Engineering's job is to give legal accurate scope facts fast, not to make disclosure calls.
6. **Post-incident review.** Required for Sev-1/2 within 10 business days: timeline, contributing causes (plural — resist single-root-cause thinking), what limited the blast radius, action items with owners and due dates tracked in {{TICKETING}}. Sev-3 gets a lightweight written summary. Reviews are blameless and shared internally by default.

## 5. Targets

| Metric | Target |
|---|---|
| Acknowledge Sev-1/2 | ≤ 15 min from page |
| Contain compromised credential | ≤ 1 h from confirmation |
| Rotate leaked secret | ≤ 4 h (≤ 1 h if public repo) |
| Post-incident review published (Sev-1/2) | ≤ 10 business days |
| Action-item completion | ≥ 90% by due date; overdue items escalate to {{EXEC_SPONSOR}} |

## 6. Preparedness

- Tabletop exercise at least twice a year, one scenario involving cloud credential compromise; findings feed the action-item tracker.
- Contact tree (legal, exec, key vendors, cyber-insurance, forensics retainer if any) checked quarterly and stored *outside* the primary SaaS stack — you may be locked out of it during the incident it's needed for.
- Break-glass access tested per the Access Control Policy.
