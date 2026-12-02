import { render, screen } from "@testing-library/react";
import { expect, it } from "vitest";
import { GroundedAssessment } from "./TriageReview";

it("links a verified severity source and labels a fact-backed RCA as a hypothesis", () => {
  const evidence = {
    text: "The employee reported a request for a code.",
    fact_ids: ["F001"],
  };
  render(
    <GroundedAssessment
      assessment={{
        evidence: [
          { fact_id: "F001", text: "A caller asked me to read a code." },
        ],
        result: {
          proposal: {
            proposal_id: "demo",
            incident_type: "voice_phishing",
            proposed_severity: "moderate",
            proposed_team: "security",
            reasons: [evidence],
            evidence_references: [],
            unknowns: [],
            recommended_next_questions: [],
            severity_explanation: evidence,
            severity_rubric: {
              citation:
                "incident-management.md — 2. Severity ladder (External policy template)",
              source_url: "https://example.com/incident-management.md",
            },
            root_cause: {
              status: "hypothesis",
              explanation: {
                text: "Possible support impersonation.",
                fact_ids: ["F001"],
              },
            },
          },
        },
      }}
    />,
  );
  expect(
    screen.getByRole("link", { name: /severity ladder/i }).getAttribute("href"),
  ).toBe("https://example.com/incident-management.md");
  expect(screen.getByText("Working hypothesis")).toBeTruthy();
  expect(screen.getByText("Possible support impersonation.")).toBeTruthy();
  expect(screen.getAllByText("A caller asked me to read a code.")).toHaveLength(
    2,
  );
});
