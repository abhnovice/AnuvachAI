import { afterEach, expect, it, vi } from "vitest";
import { cleanup, render, screen } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { PolicyRecommendations } from "./PolicyRecommendations";

afterEach(() => {
  cleanup();
  sessionStorage.clear();
});

const recommendation = {
  title: "Ask where a lost laptop was last seen",
  priority: "high",
  change_type: "add_section",
  policy_title: "lost-or-stolen-device-sop.md",
  section: "Report a lost or stolen laptop, phone or device",
  finding: "In three tickets the team had to ask for the location later.",
  proposed_text: "## Client sites\nLock laptops away at client sites.",
  details_to_gather: ["The client site where it was last seen"],
  evidence_ticket_ids: ["ANV-1", "ANV-2"],
};

it("analyses resolved tickets, opens evidence and saves a switched-off draft", async () => {
  const calls: [string, string, any][] = [];
  const request = vi.fn(async (path: string, method = "GET", body?: unknown) => {
    calls.push([method, path, body]);
    if (path === "/admin/policy-recommendations")
      return { ticketCount: 12, summary: "One gap.", recommendations: [recommendation] };
    return {};
  }) as any;
  const openTicket = vi.fn();
  render(
    <PolicyRecommendations request={request} openTicket={openTicket} openKnowledge={() => {}} />,
  );
  await userEvent.click(screen.getByRole("button", { name: "Analyse resolved tickets" }));
  expect(await screen.findByText("Based on 12 resolved tickets.")).toBeTruthy();
  expect(screen.getByText("High priority")).toBeTruthy();
  expect(screen.getByText("The client site where it was last seen")).toBeTruthy();

  await userEvent.click(screen.getByRole("button", { name: "ANV-1" }));
  expect(openTicket).toHaveBeenCalledWith("ANV-1");

  await userEvent.click(screen.getByRole("button", { name: "Save as draft policy" }));
  expect(await screen.findByText(/Saved as a draft, switched off/)).toBeTruthy();
  const [, path, body] = calls.at(-1)!;
  expect(path).toBe("/admin/knowledge");
  expect(body.active).toBe(false);
  expect(body.kind).toBe("company_policy");
  expect(body.filename).toMatch(/^ask-where-a-lost-laptop-was-last-seen-draft-\d{4}-\d{2}-\d{2}\.md$/);
  const text = new TextDecoder().decode(
    Uint8Array.from(atob(body.data), (c) => c.charCodeAt(0)),
  );
  expect(text).toContain("Lock laptops away at client sites.");
  expect(text).toContain(
    "Details to gather for the report:\n- The client site where it was last seen",
  );
});

it("says when there are no resolved tickets", async () => {
  const request = vi.fn(async () => ({
    ticketCount: 0,
    summary: "",
    recommendations: [],
  })) as any;
  render(
    <PolicyRecommendations request={request} openTicket={() => {}} openKnowledge={() => {}} />,
  );
  await userEvent.click(screen.getByRole("button", { name: "Analyse resolved tickets" }));
  expect(await screen.findByText(/There are no resolved tickets yet/)).toBeTruthy();
});
