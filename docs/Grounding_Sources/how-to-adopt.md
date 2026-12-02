# How to Adopt These Policies — Sizing to Company Stage

Policies fail when their ambition exceeds the organization's capacity to enforce them. A 20-person startup that adopts a 2000-person policy set gets one of two outcomes: everyone ignores the policies (and now you've trained people that policies are fiction), or the company grinds to a halt. This guide sizes the pack to three reference stages. Pick the stage that matches your *enforcement capacity*, not your ambition.

## The one rule that applies at every stage

**Never publish a "must" you cannot detect violations of.** Every mandatory statement needs an enforcement hook — a technical control, a log you actually review, or a process gate. If you can't enforce it yet, either downgrade it to "should" or don't ship the sentence.

---

## Stage 1 — ~20 people (no dedicated security staff)

**Who does security:** the CTO or a senior engineer at ~10% of their time.
**What buyers/auditors expect:** answers to security questionnaires; maybe SOC 2 pressure starting.

**Adopt:** all five policies, but ruthlessly trimmed. Delete every *[Stage 2+]* and *[Stage 3]* block. Target ≤ 2 pages each. Combine acknowledgment into onboarding (one checkbox covering the pack).

Priorities, in order of risk reduction per hour invested:

1. **Access control:** SSO + MFA everywhere it's free, offboarding checklist, one break-glass account. Skip formal quarterly reviews; do a 30-minute access sweep twice a year and write down that you did it.
2. **Change management:** branch protection + required review + CI-only deploys. This is nearly free and is the control auditors probe first.
3. **Incident management:** severity ladder, one reporting channel, the blameless rule, and the pre-authorized containment list. Skip formal IC rosters — it's whoever is senior and awake.
4. **Data classification:** you realistically need two working tiers (Confidential-and-up vs everything else) even if you publish four. Focus enforcement on the two rules that matter: customer data stays in production; secrets stay in the vault.
5. **Acceptable use:** the AI-tools section and the account rules; the rest can be light.

**Anti-pattern to avoid:** buying a compliance-automation platform and publishing its 24 default policies verbatim. Auditors read those as wallpaper; so do employees.

---

## Stage 2 — ~200 people (first security hire(s), compliance is revenue-blocking)

**Who does security:** 1–3 dedicated people; IT function exists; SOC 2 Type II and/or ISO 27001 likely in flight.

**Adopt:** the full pack including *[Stage 2+]* sections. What changes qualitatively:

- **Reviews become real.** Quarterly privileged-access reviews with recorded keep/reduce/revoke decisions. Automate the evidence capture or it will silently stop happening around quarter 3.
- **The access matrix becomes load-bearing.** Role-based baseline grants via IdP groups; joiner/mover/leaver driven by HRIS triggers.
- **Exception register.** A real one, with expiry dates and a quarterly review. Stage 2 is where undocumented exceptions start accumulating into audit findings.
- **Policy governance:** named owner per policy, annual review with recorded approval, version history in git, acknowledgment tracking per person (your HRIS or compliance platform can do this — this is the one thing those platforms are genuinely good at).
- **Training:** onboarding + annual refresh, short and specific to *your* rules, not generic marketplace modules.

**New failure mode at this stage:** policy–reality divergence. Engineering evolves (new cloud accounts, new tools) faster than documents. Countermeasure: policies reference living systems ("the approved-systems list at {{LINK}}") rather than embedding lists that rot.

---

## Stage 3 — ~2000 people (security org, multiple products, regulators and enterprise customers)

**Who does security:** a security organization with GRC function; possibly a CISO reporting outside engineering.

What changes is not the policies' content so much as their *machinery*:

- **Hierarchy:** short board-approved top-level policies (stable, reviewed annually) with standards and procedures underneath that teams can change faster. This pack's documents become the standards layer; write a 1-page policy above each.
- **Enforcement moves to platform:** JIT privileged access, admin-by-request endpoints, DLP on egress channels, automated evidence pipelines. Manual attestation should be the exception.
- **Local variance:** business units and geographies need documented deviations (works councils, local law — e.g. monitoring language in §8 of Acceptable Use needs legal review per jurisdiction). Build a variance mechanism instead of forking documents.
- **Metrics and assurance:** each policy gets 2–3 health metrics (offboarding SLA hit rate, emergency-change rate, review completion) reported to the risk committee; internal audit samples controls independently.
- **Incident management** grows regulatory muscle: named comms lead roster, disclosure counsel on retainer, per-regulation notification playbooks, and exercises that include executives, not just engineers.

**Anti-pattern to avoid:** the policy team as a document factory disconnected from platform engineering. At 2000 people, a policy statement without a corresponding platform control is a finding waiting for its audit.

---

## Rollout sequence (any stage)

1. Draft → review with the people who must live under it (engineering leads especially; their veto now is cheaper than their workaround later).
2. Executive approval, recorded (PR approval or signed page).
3. Announce with a "what changes for you" summary — nobody reads the policy itself on day one.
4. Wire the enforcement hooks the same week. This is the step most rollouts skip.
5. Calendar the first review before you close the project.
