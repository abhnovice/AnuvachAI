import { useState } from "react";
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
      severity_explanation?: Explanation | null;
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
}: {
  triage?: LocalTriage;
  loading?: boolean;
  assessment?: Pick<LocalTriage, "result" | "evidence">;
}) {
  const displayed = assessment?.result?.proposal?.root_cause
    ? assessment
    : triage;
  const proposal = displayed?.result?.proposal;
  const rubric = proposal?.severity_rubric;
  function explain(reason: Explanation) {
    return (
      <>
        <p>{reason.text}</p>
        <ul>
          {reason.fact_ids.map((id) => (
            <li key={id}>
              <strong>{id}</strong>{" "}
              {displayed?.evidence?.find((item) => item.fact_id === id)?.text}
            </li>
          ))}
        </ul>
      </>
    );
  }
  return (
    <section aria-label="Incident assessment">
      <h3>Severity explanation</h3>
      {proposal?.severity_explanation ? (
        <>
          <p>Suggested severity: {label(proposal.proposed_severity)}</p>
          {explain(proposal.severity_explanation)}
        </>
      ) : (
        <p>
          {loading
            ? "Loading severity explanation…"
            : "Severity explanation is unavailable."}
        </p>
      )}
      {rubric ? (
        <p>
          {rubric.source_url ? (
            <a href={rubric.source_url} target="_blank" rel="noreferrer">
              {rubric.citation}
            </a>
          ) : (
            rubric.citation
          )}
        </p>
      ) : loading ? null : (
        <p>Severity rubric unavailable.</p>
      )}
      <h3>Root cause analysis</h3>
      {proposal?.root_cause ? (
        <>
          <p>
            {proposal.root_cause.status === "hypothesis"
              ? "Working hypothesis"
              : "Cause undetermined"}
          </p>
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
}: {
  triage: LocalTriage;
  automaticallyClosed?: boolean;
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
    triage.review?.severity ?? proposal?.proposed_severity ?? "unassessed",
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
        Suggested severity {label(proposal.proposed_severity)}, team{" "}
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
