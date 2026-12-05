import { afterEach, expect, it, vi } from "vitest";
import {
  cleanup,
  fireEvent,
  render,
  screen,
  waitFor,
  within,
} from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { App } from "./App";
import { buildDashboard } from "../../../services/api/src/analytics";
import type { Report } from "../../../services/api/src/contracts";
afterEach(() => {
  cleanup();
  vi.restoreAllMocks();
});
it("loads a ticket, persists a status change and confirms escalation separately", async () => {
  let report: Report & { audit: [] } = {
    id: "ANV-demo",
    status: "submitted",
    createdAt: new Date().toISOString(),
    updatedAt: new Date().toISOString(),
    version: 1,
    assignment: null,
    facts: {
      employeeId: "demo-employee",
      confirmed: true,
      description: "Sample support call",
      incidentType: "support_call",
      language: "english",
      appName: "",
      evidenceNotes: "",
      observations: [],
    },
    audit: [],
  };
  const changes: string[] = [];
  vi.stubGlobal(
    "fetch",
    vi.fn(async (path: string, options: RequestInit) => {
      if (options.method !== "GET") {
        const body = JSON.parse(options.body as string);
        changes.push(path);
        report = {
          ...report,
          status: body.status ?? "escalated",
          version: report.version + 1,
        };
      }
      return {
        ok: true,
        json: async () =>
          path.includes("/dashboard")
            ? buildDashboard([report], [], new Date())
            : path.includes("?view=admin") || options.method !== "GET"
              ? report
              : [report],
      };
    }),
  );
  const user = userEvent.setup();
  render(<App />);
  const desk = screen.getByRole("link", {
    name: "Open the Security Desk agent in Gemini Enterprise (new tab)",
  });
  expect(desk.getAttribute("href")).toContain("/r/agent/2060500108492019124");
  expect(desk.getAttribute("target")).toBe("_blank");
  expect(desk.getAttribute("rel")).toContain("noopener");
  await user.click(await screen.findByRole("button", { name: "ANV-demo" }));
  expect(
    screen.queryByRole("img", { name: "Weekly incoming report counts" }),
  ).toBeNull();
  expect(screen.getByRole("region", { name: "Report detail" })).toBeTruthy();
  await user.selectOptions(
    await screen.findByLabelText("New status"),
    "in_review",
  );
  await user.click(screen.getByRole("button", { name: "Save status" }));
  await waitFor(() =>
    expect(changes).toContain("/api/v1/reports/ANV-demo/status"),
  );
  await user.type(
    screen.getByLabelText("Decision reason"),
    "Sample review needed",
  );
  await user.click(
    screen.getByRole("button", { name: "Review escalation decision" }),
  );
  expect(changes.length).toBe(1);
  await user.click(screen.getByRole("button", { name: "Cancel" }));
  expect(changes.length).toBe(1);
  await user.click(
    screen.getByRole("button", { name: "Review escalation decision" }),
  );
  await user.click(screen.getByRole("button", { name: "Confirm decision" }));
  await waitFor(() => expect(changes.length).toBe(2));
  await user.click(await screen.findByRole("button", { name: "Close report" }));
  await waitFor(() => expect(report.status).toBe("closed"));
  expect(changes.at(-1)).toBe("/api/v1/reports/ANV-demo/status");
});

it("groups dashboard categories, opens notices in All Reports and chats about a selected ticket", async () => {
  history.replaceState(null, "", "#dashboard");
  vi.spyOn(window, "scrollTo").mockImplementation(() => {});
  const createdAt = new Date().toISOString();
  const notifications = [
    { id: "ANV-alert", summary: "Caller asked for an access code", createdAt },
  ];
  const report: Report = {
    id: "ANV-alert",
    status: "submitted",
    createdAt,
    updatedAt: createdAt,
    version: 1,
    assignment: null,
    facts: {
      employeeId: "demo-employee",
      confirmed: true,
      description: notifications[0].summary,
      incidentType: "voice_phishing",
      language: "english",
      appName: "",
      evidenceNotes: "",
      observations: [],
    },
  };
  const requests: unknown[] = [];
  const fetch = vi.fn(async (path: string, options: RequestInit) => {
    const json = path.includes("/notifications")
      ? notifications
      : path.includes("/assistant")
        ? (requests.push(JSON.parse(options.body as string)),
          {
            reply: "Open All reports to review the caller’s statement.",
            source: "security_desk",
          })
        : path.includes("/dashboard")
          ? buildDashboard([report], [], new Date())
          : path.includes("&translate=")
            ? { translation: "A caller requested an access code." }
            : path.includes("?view=admin")
              ? report
              : [
                  {
                    ...report,
                    queueSeverity: {
                      severity: "moderate",
                      source: "suggested",
                    },
                  },
                ];
    return { ok: true, json: async () => json };
  });
  vi.stubGlobal("fetch", fetch);
  const user = userEvent.setup();
  render(<App />);
  const categories = await screen.findByRole("img", {
    name: "Incident category distribution across 1 reports",
  });
  const mix = categories.closest("section")!;
  const labels = within(mix).getAllByRole("button");
  expect(labels.at(-1)?.textContent).toContain("Other");
  await user.click(within(mix).getByRole("button", { name: /Vishing/ }));
  await waitFor(() =>
    expect(
      fetch.mock.calls.some(([url]) => url.includes("incidentGroup=vishing")),
    ).toBe(true),
  );

  await user.click(
    await screen.findByRole("button", { name: /Incident notifications/ }),
  );
  await user.click(
    screen.getByRole("button", {
      name: /Caller asked for an access code.*ANV-alert/,
    }),
  );
  expect(
    screen.queryByRole("button", { name: /Incident notifications/ }),
  ).toBeNull();
  const detail = await screen.findByRole("region", { name: "Report detail" });
  expect(await within(detail).findByText("ANV-alert")).toBeTruthy();
  expect(screen.getAllByRole("columnheader")[0].textContent).toBe(
    "Issue description",
  );
  expect(screen.getByRole("columnheader", { name: "Severity" })).toBeTruthy();
  expect(screen.getByText("Moderate")).toBeTruthy();
  expect(
    await within(detail).findByText("A caller requested an access code."),
  ).toBeTruthy();
  expect(
    screen.queryByRole("button", { name: "Translate description" }),
  ).toBeNull();
  expect(
    screen.queryByRole("region", { name: "Website assistant" }),
  ).toBeNull();

  await user.click(screen.getByRole("button", { name: "Website assistant" }));
  const chat = screen.getByRole("region", { name: "Website assistant" });
  await user.type(within(chat).getByRole("textbox"), "Summarize this ticket");
  await user.click(within(chat).getByRole("button", { name: "Send question" }));
  expect(
    await within(chat).findByText(
      "Open All reports to review the caller’s statement.",
    ),
  ).toBeTruthy();
  expect(
    within(chat).getByText(
      "Security Desk agent · Gemini Enterprise Agent Platform",
    ),
  ).toBeTruthy();
  expect(requests[0]).toMatchObject({ ticketId: "ANV-alert", view: "reports" });
  history.replaceState(null, "", "#reports");
});

it("filters the report queue to tickets in the selected dashboard week", async () => {
  history.replaceState(null, "", "#dashboard");
  vi.spyOn(window, "scrollTo").mockImplementation(() => {});
  const createdAt = new Date().toISOString();
  const report: Report = {
    id: "ANV-weekly",
    status: "submitted",
    createdAt,
    updatedAt: createdAt,
    version: 1,
    assignment: null,
    facts: {
      employeeId: "demo-employee",
      confirmed: true,
      description: "Sample caller requested an access code",
      incidentType: "voice_phishing",
      language: "english",
      appName: "",
      evidenceNotes: "",
      observations: [],
    },
  };
  vi.stubGlobal(
    "fetch",
    vi.fn(async (path: string) => {
      const json = path.includes("/dashboard")
        ? buildDashboard([report], [], new Date())
        : path.includes("&translate=")
          ? { translation: "A caller requested an access code." }
          : [report];
      return { ok: true, json: async () => json };
    }),
  );
  const user = userEvent.setup();
  const { container } = render(<App />);
  await screen.findByRole("img", { name: "Weekly incoming report counts" });
  const points = container.querySelectorAll(".trend-chart circle[tabindex]");
  fireEvent.click(points.item(points.length - 1));
  expect(
    await screen.findByRole("button", { name: "ANV-weekly" }),
  ).toBeTruthy();
  expect(container.querySelector(".queue-scope-note")?.textContent).toContain(
    "UTC",
  );
  history.replaceState(null, "", "#reports");
});

it.each([true, false])(
  "opens a historical ticket independently of RCA availability (%s)",
  async (supportsAssessment) => {
    history.replaceState(null, "", "#reports");
    const report: Report = {
      id: "ANV-legacy",
      status: "closed",
      version: 3,
      createdAt: new Date().toISOString(),
      updatedAt: new Date().toISOString(),
      assignment: null,
      facts: {
        employeeId: "demo-employee",
        confirmed: true,
        description:
          "The employee found the laptop after reporting it missing.",
        incidentType: "other",
        language: "english",
        appName: "",
        evidenceNotes: "",
        observations: [],
      },
    };
    const reason = {
      text: "The report does not establish why the laptop went missing.",
      fact_ids: ["F001"],
    };
    const assessment = {
      evidence: [{ fact_id: "F001", text: report.facts.description }],
      result: {
        proposal: {
          proposed_severity: "unassessed",
          severity_explanation: reason,
          root_cause: { status: "undetermined", explanation: reason },
        },
      },
    };
    const fetchMock = vi.fn(async (path: string) => {
      if (path.endsWith("?view=admin&assess=true")) {
        return supportsAssessment
          ? { ok: true, json: async () => ({ ...report, assessment }) }
          : {
              ok: false,
              status: 400,
              json: async () => ({ error: "Invalid input" }),
            };
      }
      return {
        ok: true,
        json: async () =>
          path.includes("/dashboard")
            ? buildDashboard([report], [], new Date())
            : path.endsWith("?view=admin")
              ? report
              : [report],
      };
    });
    vi.stubGlobal("fetch", fetchMock);
    const user = userEvent.setup();
    render(<App />);
    await user.click(await screen.findByRole("button", { name: "ANV-legacy" }));
    expect(
      await screen.findByText(
        supportsAssessment
          ? "Cause undetermined"
          : "Root cause analysis is unavailable.",
      ),
    ).toBeTruthy();
    expect(screen.getByRole("region", { name: "Report detail" })).toBeTruthy();
    expect(screen.queryByText("Invalid input")).toBeNull();
    const detailCalls = fetchMock.mock.calls
      .map(([path]) => path)
      .filter(
        (path) =>
          path.includes("/reports/ANV-legacy?") && !path.includes("translate="),
      );
    expect(detailCalls).toEqual([
      "/api/v1/reports/ANV-legacy?view=admin&assess=true",
      "/api/v1/reports/ANV-legacy?view=admin",
      "/api/v1/reports/ANV-legacy?view=admin&assess=true",
    ]);
  },
);

it("loads suggested queue severity without opening RCA and preserves reviewed severity", async () => {
  history.replaceState(null, "", "#reports");
  const report = {
    id: "ANV-auto-severity",
    version: 1,
    status: "submitted",
    createdAt: new Date().toISOString(),
    updatedAt: new Date().toISOString(),
    assignment: null,
    facts: {
      description: "The employee reported a stolen password.",
      incidentType: "other",
      language: "english",
      observations: [],
    },
    queueSeverity: { severity: "unassessed", source: null },
  };
  const reviewed = {
    ...report,
    id: "ANV-reviewed",
    queueSeverity: { severity: "low", source: "reviewed" },
  };
  let resolveAssessment!: (value: unknown) => void;
  const pending = new Promise((resolve) => {
    resolveAssessment = resolve;
  });
  const fetchMock = vi.fn(async (path: string) => ({
    ok: true,
    json: async () =>
      path.includes("assess=true")
        ? pending
        : path.includes("/dashboard")
          ? buildDashboard([], [], new Date())
          : [report, reviewed],
  }));
  vi.stubGlobal("fetch", fetchMock);
  render(<App />);
  await screen.findByRole("button", { name: report.id });
  expect(await screen.findByText("Loading…")).toBeTruthy();
  expect(screen.getByText("Low")).toBeTruthy();
  expect(screen.queryByText("Severity explanation")).toBeNull();
  resolveAssessment({
    ...report,
    assessment: {
      result: {
        proposal: {
          proposed_severity: "high",
          severity_explanation: {
            text: "Reported credential compromise.",
            fact_ids: ["F001"],
          },
        },
      },
    },
  });
  expect(await screen.findByText("High")).toBeTruthy();
  expect(screen.getByText("Low")).toBeTruthy();
  expect(
    fetchMock.mock.calls.some(
      ([path]) =>
        path.includes("ANV-reviewed?") && path.includes("assess=true"),
    ),
  ).toBe(false);
});

it("confirms queue severity, focuses corrections, and retains saved reviews after reload", async () => {
  history.replaceState(null, "", "#reports");
  const reason = {
    text: "Reported credential exposure requires review.",
    fact_ids: ["F001"],
  };
  const makeReport = (id: string, severity: string) => ({
    id,
    status: "submitted",
    version: 2,
    createdAt: new Date().toISOString(),
    updatedAt: new Date().toISOString(),
    assignment: null,
    facts: {
      description: "The employee reported a stolen password.",
      incidentType: "other",
      language: "english",
      observations: [],
    },
    queueSeverity: { severity, source: "suggested" },
    reviewedSeverity: undefined as string | undefined,
    assessment: {
      result: {
        proposal: {
          proposal_id: id + "-proposal",
          proposed_severity: severity,
          severity_explanation: reason,
          analysis_version: 2,
          root_cause: { status: "undetermined", explanation: reason },
        },
      },
    },
  });
  const reports = [
    makeReport("ANV-confirm", "high"),
    makeReport("ANV-correct", "moderate"),
  ];
  const saved: { id: string; severity: string }[] = [];
  vi.stubGlobal(
    "fetch",
    vi.fn(async (path: string, options: RequestInit) => {
      const report = reports.find((row) => path.includes(row.id));
      if (path.endsWith("/severity-review")) {
        const body = JSON.parse(options.body as string);
        expect(body.expectedVersion).toBe(report!.version);
        report!.reviewedSeverity = body.severity;
        report!.version++;
        report!.queueSeverity = { severity: body.severity, source: "reviewed" };
        saved.push({ id: report!.id, severity: body.severity });
      }
      const result = path.includes("/dashboard")
        ? buildDashboard([], [], new Date())
        : path.includes("/notifications")
          ? []
          : (report ?? reports);
      return { ok: true, json: async () => structuredClone(result) };
    }),
  );
  const user = userEvent.setup();
  const view = render(<App />);
  await user.click(
    await screen.findByRole("button", {
      name: "Confirm severity for ANV-confirm",
    }),
  );
  await waitFor(() =>
    expect(saved).toEqual([{ id: "ANV-confirm", severity: "high" }]),
  );
  expect(
    screen.queryByRole("button", { name: "Confirm severity for ANV-confirm" }),
  ).toBeNull();
  expect(
    screen.getByRole("button", { name: "Confirm severity for ANV-correct" }),
  ).toBeTruthy();
  await user.click(
    screen.getByRole("button", { name: "Change severity for ANV-correct" }),
  );
  const detail = screen.getByRole("region", { name: "Report detail" });
  const editor = await within(detail).findByLabelText("Reviewed severity");
  await waitFor(() => expect(document.activeElement).toBe(editor));
  await user.selectOptions(editor, "critical");
  await user.click(
    within(detail).getByRole("button", { name: "Save reviewed severity" }),
  );
  await waitFor(() =>
    expect(saved.at(-1)).toEqual({ id: "ANV-correct", severity: "critical" }),
  );
  expect(await screen.findByText("Confirmed severity: critical")).toBeTruthy();
  view.unmount();
  render(<App />);
  await screen.findByRole("button", { name: "ANV-correct" });
  expect(screen.getByText("Critical")).toBeTruthy();
  expect(screen.getByText("High")).toBeTruthy();
  expect(
    screen.queryByRole("button", { name: /Confirm severity for/ }),
  ).toBeNull();
});
