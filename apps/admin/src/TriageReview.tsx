import { useEffect, useState, type ReactNode } from "react";
import { incidentCategories, useLocalization } from "./localization";

type Explanation = { text: string; fact_ids: string[] };

export type LocalTriage = {
  status: "pending" | "completed" | "human_review";
  failure?: "unavailable" | "invalid_analysis";
  result?: {
    responder?: string;
    model?: string;
    proposal: {
      proposal_id: string;
      incident_type: string;
      proposed_severity: string;
      proposed_team: string;
      reasons: Explanation[];
      policy_basis?: string | null;
      severity_explanation?: Explanation | null;
      analysis_version?: 2 | null;
      fact_summaries?: { fact_id: string; explains: string }[];
      severity_rubric?: { citation: string; source_url?: string | null } | null;
      root_cause?: {
        status: "hypothesis" | "undetermined";
        explanation: Explanation;
      } | null;
      evidence_references: { fact_id: string; explains: string }[];
      unknowns: string[];
      recommended_next_questions: string[];
    };
  };
  evidence?: { fact_id: string; text: string }[];
  review?: {
    decision: "accepted" | "amended";
    severity: string;
    team: string;
    incidentType?: string;
  };
};

const label = (value: string) => value.replaceAll("_", " ");

export function GroundedAssessment({
  triage,
  assessment,
  loading = false,
  language = "en",
  translate,
  failure,
  severityActions,
  reviewedSeverity,
}: {
  triage?: LocalTriage;
  severityActions?: ReactNode;
  reviewedSeverity?: string;
  loading?: boolean;
  failure?: "not_configured" | "unavailable" | "invalid_analysis";
  language?: string;
  translate?: (language: string, texts: string[]) => Promise<string[]>;
  assessment?: Pick<LocalTriage, "result" | "evidence">;
}) {
  const displayed = assessment?.result?.proposal?.severity_explanation
    ? assessment
    : triage;
  const proposal = displayed?.result?.proposal;
  const rubric = proposal?.severity_rubric;
  const policyBasis = rubric
    ? proposal?.policy_basis ||
      `Policy reference: ${rubric.citation}. This section supplies the criteria for the suggested severity. ${proposal?.severity_explanation?.text ?? ""} It is cited to explain how the reported evidence informs prioritization. This external template supports a recommendation requiring human review.`
    : undefined;
  const severityHeading = "Severity explanation";
  const causeHeading = "Root cause analysis";
  const severity = reviewedSeverity
    ? "Confirmed severity: " + label(reviewedSeverity)
    : proposal?.severity_explanation
      ? "Suggested severity: " + label(proposal.proposed_severity)
      : "";
  const cause =
    proposal?.root_cause?.status === "hypothesis"
      ? "Working hypothesis"
      : "Cause undetermined";
  const payload = JSON.stringify([
    ...new Set(
      [
        policyBasis,
        severityHeading,
        causeHeading,
        severity,
        ...(proposal?.root_cause
          ? [cause, proposal.root_cause.explanation.text]
          : []),
        proposal?.severity_explanation?.text,
        ...(proposal?.fact_summaries ?? []).map((item) => item.explains),
      ].filter((item): item is string => !!item),
    ),
  ]);
  const [translation, setTranslation] = useState<{
    language: string;
    payload: string;
    texts: Map<string, string>;
  }>();
  useEffect(() => {
    if (language === "en" || !translate || !proposal) return;
    let active = true;
    const texts = JSON.parse(payload) as string[];
    void translate(language, texts)
      .then((result) => {
        if (active && result.length === texts.length) {
          setTranslation({
            language,
            payload,
            texts: new Map(texts.map((text, index) => [text, result[index]])),
          });
        }
      })
      .catch(() => {
        // Keep the canonical English assessment visible when translation is unavailable.
      });
    return () => {
      active = false;
    };
  }, [language, payload, translate, proposal]);
  const display = (text: string) =>
    language !== "en" &&
    translation?.language === language &&
    translation.payload === payload
      ? (translation.texts.get(text) ?? text)
      : text;

  function explain(reason: Explanation) {
    return (
      <>
        <p>{display(reason.text)}</p>
        <ul>
          {reason.fact_ids.map((id) => {
            const summary = proposal?.fact_summaries?.find(
              (item) => item.fact_id === id,
            )?.explains;
            return (
              <li key={id}>
                <strong>{id}</strong>{" "}
                {summary
                  ? display(summary)
                  : proposal?.analysis_version !== 2
                    ? displayed?.evidence?.find((item) => item.fact_id === id)
                        ?.text
                    : null}
              </li>
            );
          })}
        </ul>
      </>
    );
  }
  return (
    <section className="incident-assessment" aria-label="Incident assessment">
      <h3>{display(severityHeading)}</h3>
      {reviewedSeverity && !proposal?.severity_explanation && (
        <p>
          {display(severity)} {severityActions}
        </p>
      )}
      {proposal?.severity_explanation ? (
        <>
          <div className="assessment-severity">
            <strong>{display(severity)}</strong>
            {severityActions}
            {!reviewedSeverity && (
              <small>AI recommendation pending human review</small>
            )}
          </div>
          {explain(proposal.severity_explanation)}
        </>
      ) : (
        <p>
          {loading
            ? "Loading severity explanation…"
            : triage?.status === "pending"
              ? "Loading severity explanation…"
              : failure === "not_configured"
                ? "Severity analysis is not configured. Assign a reviewed severity below."
                : failure === "invalid_analysis"
                  ? "Severity analysis could not be validated. Assign a reviewed severity below."
                  : "Severity analysis is temporarily unavailable. Retry or assign a reviewed severity below."}
        </p>
      )}
      {!reviewedSeverity && !proposal?.severity_explanation && severityActions}
      {rubric ? (
        <div className="assessment-policy">
          <h4>Policy reference</h4>
          <p>
            {rubric.source_url ? (
              <a href={rubric.source_url} target="_blank" rel="noreferrer">
                {rubric.citation}
              </a>
            ) : (
              rubric.citation
            )}
          </p>
          {policyBasis && (
            <p>{display(policyBasis)}</p>
          )}
        </div>
      ) : loading ? null : (
        <p>Severity rubric unavailable.</p>
      )}
      <h3>{display(causeHeading)}</h3>
      {proposal?.root_cause ? (
        <>
          <p>{display(cause)}</p>
          {explain(proposal.root_cause.explanation)}
        </>
      ) : (
        <p>
          {triage?.status === "pending"
            ? "Awaiting triage."
            : loading
              ? "Generating root cause analysis…"
              : "Root cause analysis is unavailable."}
        </p>
      )}
    </section>
  );
}

export function TriageReview({
  triage,
  save,
  automaticallyClosed = false,
  assessedSeverity,
  reviewedSeverity,
}: {
  triage: LocalTriage;
  automaticallyClosed?: boolean;
  assessedSeverity?: string;
  reviewedSeverity?: string;
  save: (review: {
    proposalId: string;
    incidentType: string;
    severity: string;
    team: string;
  }) => void;
}) {
  const proposal = triage.result?.proposal;
  const { enumLabel } = useLocalization();
  const [incidentType, setIncidentType] = useState(
    triage.review?.incidentType ?? proposal?.incident_type ?? "other",
  );
  const [severity, setSeverity] = useState(
    reviewedSeverity ??
      triage.review?.severity ??
      assessedSeverity ??
      proposal?.proposed_severity ??
      "unassessed",
  );
  const [team, setTeam] = useState(
    triage.review?.team ?? proposal?.proposed_team ?? "unknown",
  );
  if (!proposal) {
    return (
      <section aria-label="AI proposal">
        <h3>AI proposal</h3>
        <p>
          {triage.failure === "invalid_analysis"
            ? "Analysis could not be validated. Human review required."
            : triage.failure === "unavailable"
              ? "Triage temporarily unavailable. Human review required. The API will retry."
              : "Triage pending. You can review the confirmed ticket now."}
        </p>
      </section>
    );
  }
  return (
    <section aria-label="AI proposal">
      <h3>AI proposal</h3>
      {triage.result?.responder && (
        <p>
          {triage.result.responder}
          {triage.result.model ? ` · ${triage.result.model}` : ""}
        </p>
      )}
      <p>
        {automaticallyClosed
          ? "Automatically closed. You can still review this proposal."
          : "Human review required."}{" "}
        Suggested severity{" "}
        {label(assessedSeverity ?? proposal.proposed_severity)}, team{" "}
        {label(proposal.proposed_team)}, incident type{" "}
        {enumLabel(proposal.incident_type)}.
      </p>
      <ul>
        {proposal.reasons.map((reason, index) => (
          <li key={index}>
            {reason.text} ({reason.fact_ids.join(", ")})
          </li>
        ))}
      </ul>
      <dl>
        {proposal.evidence_references.map((ref, index) => (
          <div key={index}>
            <dt>{ref.fact_id}</dt>
            <dd>
              {
                triage.evidence?.find((item) => item.fact_id === ref.fact_id)
                  ?.text
              }{" "}
              · {ref.explains}
            </dd>
          </div>
        ))}
      </dl>
      {proposal.unknowns.length > 0 && (
        <p>Unknowns: {proposal.unknowns.join(" · ")}</p>
      )}
      {proposal.recommended_next_questions.length > 0 && (
        <p>Next questions: {proposal.recommended_next_questions.join(" · ")}</p>
      )}
      {triage.review && (
        <p role="status">
          AI proposal {triage.review.decision}. Reviewed severity{" "}
          {label(triage.review.severity)}, team {label(triage.review.team)}.
        </p>
      )}
      <form
        onSubmit={(event) => {
          event.preventDefault();
          save({
            proposalId: proposal.proposal_id,
            incidentType,
            severity,
            team,
          });
        }}
      >
        <label>
          Reviewed incident type
          <select
            value={incidentType}
            onChange={(event) => setIncidentType(event.target.value)}
          >
            {incidentCategories.map((value) => (
              <option key={value} value={value}>
                {enumLabel(value)}
              </option>
            ))}
          </select>
        </label>
        <label>
          Reviewed severity
          <select
            value={severity}
            onChange={(event) => setSeverity(event.target.value)}
          >
            {["unassessed", "low", "moderate", "high", "critical"].map(
              (value) => (
                <option key={value} value={value}>
                  {label(value)}
                </option>
              ),
            )}
          </select>
        </label>
        <label>
          Reviewed team
          <select
            value={team}
            onChange={(event) => setTeam(event.target.value)}
          >
            {["unknown", "security", "it_support", "data_protection"].map(
              (value) => (
                <option key={value} value={value}>
                  {label(value)}
                </option>
              ),
            )}
          </select>
        </label>
        <button type="submit">
          {severity === proposal.proposed_severity &&
          team === proposal.proposed_team &&
          incidentType === proposal.incident_type
            ? "Accept AI proposal"
            : "Save amended proposal"}
        </button>
      </form>
    </section>
  );
}

export function SeverityReview({
  severity,
  save,
}: {
  severity?: string;
  save: (severity: string) => void;
}) {
  const [value, setValue] = useState(severity ?? "unassessed");
  return (
    <form
      onSubmit={(event) => {
        event.preventDefault();
        save(value);
      }}
    >
      <label>
        Reviewed severity
        <select
          id="severity-editor"
          value={value}
          onChange={(event) => setValue(event.target.value)}
        >
          {["low", "moderate", "high", "critical", "unassessed"].map(
            (option) => (
              <option key={option} value={option}>
                {label(option)}
              </option>
            ),
          )}
        </select>
      </label>
      <button type="submit">Save reviewed severity</button>
    </form>
  );
}
