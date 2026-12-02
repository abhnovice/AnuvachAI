import { render, screen } from "@testing-library/react";
import { expect, it, vi } from "vitest";
import { GroundedAssessment } from "./TriageReview";

it("links a verified severity source and labels a fact-backed RCA as a hypothesis and localizes only on request", async () => {
  const evidence = {
    text: "The employee reported a request for a code.",
    fact_ids: ["F001"],
  };
  const assessment: NonNullable<
    React.ComponentProps<typeof GroundedAssessment>["assessment"]
  > = {
    evidence: [{ fact_id: "F001", text: "A caller asked me to read a code." }],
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
        policy_basis:
          "Section 2, Severity ladder, is cited because it provides the criteria for prioritizing this reported code request. The employee describes possible social engineering, while successful access and resulting impact remain unconfirmed. The suggested moderate rating reflects that uncertainty and requires administrator review against the external policy template.",
        severity_explanation: evidence,
        analysis_version: 2,
        fact_summaries: [
          { fact_id: "F001", explains: "A caller asked me to read a code." },
        ],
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
  };
  const translate = vi.fn(async (_language: string, texts: string[]) =>
    texts.map((text) =>
      text === "Possible support impersonation."
        ? "संभावित आईटी प्रतिरूपण।"
        : text,
    ),
  );
  const { rerender } = render(
    <GroundedAssessment assessment={assessment} translate={translate} />,
  );
  expect(
    screen.getByRole("link", { name: /severity ladder/i }).getAttribute("href"),
  ).toBe("https://example.com/incident-management.md");
  expect(
    screen.getByText(/Section 2, Severity ladder, is cited because/),
  ).toBeTruthy();
  expect(screen.getByText("Working hypothesis")).toBeTruthy();
  expect(screen.getByText("Possible support impersonation.")).toBeTruthy();
  expect(screen.getAllByText("A caller asked me to read a code.")).toHaveLength(
    2,
  );
  expect(translate).not.toHaveBeenCalled();
  rerender(
    <GroundedAssessment
      language="hi"
      assessment={assessment}
      translate={translate}
    />,
  );
  expect(await screen.findByText("संभावित आईटी प्रतिरूपण।")).toBeTruthy();
  expect(translate).toHaveBeenCalledTimes(1);
  rerender(
    <GroundedAssessment
      language="en"
      assessment={assessment}
      translate={translate}
    />,
  );
  expect(screen.getByText("Possible support impersonation.")).toBeTruthy();
});
