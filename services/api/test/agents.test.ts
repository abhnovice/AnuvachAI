import assert from "node:assert/strict";
import { once } from "node:events";
import { createServer } from "node:http";
import { mkdtemp, rm } from "node:fs/promises";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { setTimeout as delay } from "node:timers/promises";
import { test } from "node:test";
import { buildApp } from "../src/app.js";

test("existing ticket survives peer outage, restart, and duplicate submission", async () => {
  let available = false;
  let calls = 0;
  const context = [
    { speaker: "employee", text: "A caller claimed to be from IT." },
  ];
  const reportingRequests: unknown[] = [];
  const briefingRequests: unknown[] = [];
  const translations: unknown[] = [];
  const assistantRequests: any[] = [];
  const peer = createServer(async (request, response) => {
    let body = "";
    for await (const chunk of request) body += chunk;
    response.setHeader("Content-Type", "application/json");
    if (request.url === "/internal/reporting/turn") {
      reportingRequests.push(JSON.parse(body).context);
      response.end(
        JSON.stringify({
          reply: "When did it happen?",
          unknowns: ["Time"],
          ticketDraft: {
            description: "A caller asked for a code.",
            app_name: "ExampleApp",
            evidence_notes: "",
            incident_type: "support_call",
            unknowns: ["Time"],
          },
        }),
      );
      return;
    }
    if (request.url === "/internal/reporting/access-briefing") {
      briefingRequests.push(JSON.parse(body));
      response.end(
        JSON.stringify({
          reply: "Permission counts are not evidence of misuse.",
        }),
      );
      return;
    }
    if (request.url === "/internal/reporting/translate") {
      translations.push(JSON.parse(body));
      response.end(JSON.stringify({ translation: "किसी ने कोड माँगा।" }));
      return;
    }
    if (request.url === "/internal/admin/assistant") {
      assistantRequests.push(JSON.parse(body));
      response.end(
        JSON.stringify({
          reply: "Open All Reports to view the selected ticket.",
        }),
      );
      return;
    }
    calls++;
    if (!available) {
      response.writeHead(503).end("{}");
      return;
    }
    const { report_id } = JSON.parse(body);
    response.end(
      JSON.stringify({
        taskId: "local-task-1",
        latencyMs: 5,
        responder: "synthetic responder",
        proposal: {
          proposal_id: "local-proposal-1",
          report_id,
          report_revision: 1,
          incident_type: "voice_phishing",
          proposed_severity: "unassessed",
          proposed_team: "security",
          human_review_required: true,
          reasons: [
            { text: "Employee reports a request.", fact_ids: ["F001"] },
          ],
          evidence_references: [
            { fact_id: "F001", explains: "Reported request." },
          ],
          unknowns: [],
          recommended_next_questions: [],
        },
      }),
    );
  });
  peer.listen(0, "127.0.0.1");
  await once(peer, "listening");
  const address = peer.address();
  assert(address && typeof address === "object");
  const directory = await mkdtemp(join(tmpdir(), "anuvach-agent-api-"));
  const path = join(directory, "api.sqlite");
  const base = "http://127.0.0.1:" + address.port;
  let clock = Date.now();
  let app = await buildApp(path, () => new Date(clock), base);
  try {
    const draft = await app.inject({
      method: "POST",
      url: "/api/v1/reporting/turns",
      payload: {
        sessionId: "c5a6866b-69ed-4d14-baf3-32d43093dfa0",
        language: "en",
        text: "A caller asked for a code.",
        context,
      },
    });
    assert.equal(draft.statusCode, 200);
    assert.deepEqual(reportingRequests, [context]);
    assert.equal(draft.json().ticketDraft.app_name, "ExampleApp");
    const briefing = await app.inject({
      method: "POST",
      url: "/api/v1/reporting/access-briefing",
      payload: {
        language: "en",
        visibleApps: 4,
        grants: { "android.permission.CAMERA": 2 },
      },
    });
    assert.equal(briefing.statusCode, 200);
    assert.equal(
      briefing.json().reply,
      "Permission counts are not evidence of misuse.",
    );
    assert.deepEqual(briefingRequests, [
      {
        language: "en",
        visibleApps: 4,
        grants: { "android.permission.CAMERA": 2 },
      },
    ]);
    assert.equal((await app.inject("/api/v1/reports")).json().length, 0);
    const submission = {
      method: "POST" as const,
      url: "/api/v1/reports",
      headers: { "idempotency-key": "local-stage3-retry" },
      payload: {
        employeeId: "demo-employee",
        description: "A caller asked for a pairing code.",
        language: "english",
        incidentType: "support_call",
        confirmed: true,
      },
    };
    const created = await app.inject(submission);
    assert.equal(created.statusCode, 201);
    const { id } = created.json();
    const translated = await app.inject(
      "/api/v1/reports/" + id + "?translate=hi",
    );
    assert.equal(translated.statusCode, 200);
    assert.deepEqual(translated.json(), { translation: "किसी ने कोड माँगा।" });
    assert.deepEqual(translations, [
      { language: "hi", text: submission.payload.description },
    ]);
    assert.equal(
      (await app.inject("/api/v1/reports/" + id)).json().facts.description,
      submission.payload.description,
    );
    const notices = await app.inject("/api/v1/admin/notifications");
    assert.equal(notices.statusCode, 200);
    assert.equal(notices.json()[0].id, id);
    assert.equal(notices.json()[0].summary, submission.payload.description);
    const assistant = await app.inject({
      method: "POST",
      url: "/api/v1/admin/assistant",
      payload: {
        message: "Summarize this report.",
        view: "reports",
        ticketId: id,
        scope: { days: 30, group: "vishing" },
      },
    });
    assert.equal(assistant.statusCode, 200);
    assert.equal(
      assistantRequests[0].context.selected.description,
      submission.payload.description,
    );
    assert.equal(assistantRequests[0].context.reportCount, 1);
    assert.equal(
      (await app.inject("/api/v1/reports?incidentGroup=vishing")).json()[0].id,
      id,
    );
    const adminPath = "/api/v1/reports/" + id + "?view=admin";
    const poll = async (predicate: (data: any) => boolean) => {
      for (let i = 0; i < 100; i++) {
        const data = (await app.inject(adminPath)).json();
        if (predicate(data)) return data;
        await delay(25);
      }
      assert.fail("Expected ticket state was unavailable");
    };
    const pending = await poll(
      (data) => data.triage?.failure === "unavailable",
    );
    assert.equal(pending.triage.status, "pending");
    assert.equal((await app.inject(submission)).json().id, id);
    assert.equal(calls, 1);
    await app.close();
    available = true;
    clock += 5000;
    app = await buildApp(path, () => new Date(clock), base);
    const completed = await poll((data) => data.triage?.status === "completed");
    assert.equal(completed.triage.result.taskId, "local-task-1");
    assert.equal(completed.incidentCategory, "voice_phishing");
    assert.equal(completed.facts.incidentType, "support_call");
    const queue = await app.inject(
      "/api/v1/reports?incidentType=voice_phishing",
    );
    assert.equal(queue.json()[0].id, id);
    assert.equal((await app.inject(submission)).json().id, id);
    assert.equal(calls, 2);
    const review = {
      method: "POST" as const,
      url: "/api/v1/reports/" + id + "/triage-review",
      payload: {
        expectedVersion: completed.version,
        proposalId: "local-proposal-1",
        incidentType: "remote_access_scam",
        severity: "unassessed",
        team: "security",
      },
    };
    assert.equal(
      (await app.inject(review)).json().triage.review.decision,
      "amended",
    );
    assert.equal((await app.inject(review)).statusCode, 409);
    const dashboard = (
      await app.inject("/api/v1/dashboard?incidentType=remote_access_scam")
    ).json();
    assert.equal(
      dashboard.incidentMix.find(
        (row: { type: string }) => row.type === "remote_access_scam",
      ).count,
      1,
    );
    const oldQueue = await app.inject(
      "/api/v1/reports?incidentType=voice_phishing",
    );
    assert.deepEqual(oldQueue.json(), []);
    assert.equal(
      (await app.inject("/api/v1/reports/" + id)).json().triage,
      undefined,
    );
  } finally {
    await app.close();
    await new Promise<void>((resolve) => peer.close(() => resolve()));
    await rm(directory, { recursive: true });
  }
});

test("all report languages preserve reviewed native-script descriptions", async () => {
  const app = await buildApp(":memory:", () => new Date(), "");
  const cases = {
    english: "I received a suspicious support call.",
    hindi: "मुझे एक संदिग्ध सहायता कॉल आया।",
    ta: "எனக்கு சந்தேகமான ஆதரவு அழைப்பு வந்தது.",
    te: "నాకు అనుమానాస్పద మద్దతు కాల్ వచ్చింది.",
    bn: "আমি একটি সন্দেহজনক সহায়তা ফোন পেয়েছি।",
    kn: "ನನಗೆ ಅನುಮಾನಾಸ್ಪದ ಬೆಂಬಲ ಕರೆ ಬಂದಿದೆ.",
    ml: "എനിക്ക് സംശയാസ്പദമായ സഹായ കോൾ ലഭിച്ചു.",
    ur: "مجھے ایک مشکوک معاونتی کال موصول ہوئی۔",
    pa: "ਮੈਨੂੰ ਇੱਕ ਸ਼ੱਕੀ ਸਹਾਇਤਾ ਕਾਲ ਆਈ।",
  };
  try {
    for (const [language, text] of Object.entries(cases)) {
      const description = `${text} ${text}`;
      const response = await app.inject({
        method: "POST",
        url: "/api/v1/reports",
        headers: { "idempotency-key": "stage3-language-" + language },
        payload: {
          employeeId: "demo-employee",
          description,
          language,
          incidentType: "support_call",
          confirmed: true,
        },
      });
      assert.equal(response.statusCode, 201);
      const report = (
        await app.inject("/api/v1/reports/" + response.json().id)
      ).json();
      assert.equal(report.facts.description, description);
      assert.equal(report.facts.language, language);
    }
  } finally {
    await app.close();
  }
});

test("only grounded low severity is automatically closed and audited", async () => {
  const peer = createServer(async (request, response) => {
    let body = "";
    for await (const chunk of request) body += chunk;
    const { report_id, facts } = JSON.parse(body);
    const incomplete = facts[0].text.includes("unverified");
    const ungrounded = facts[0].text.includes("no rubric");
    const reason = {
      text: "The report describes the outcome.",
      fact_ids: ["F001"],
    };
    response.setHeader("Content-Type", "application/json");
    response.end(
      JSON.stringify({
        taskId: "grounded-task",
        latencyMs: 5,
        responder: "Gemini responder",
        proposal: {
          proposal_id: "grounded-" + report_id,
          report_id,
          report_revision: 1,
          incident_type: "mistaken_report",
          proposed_severity: "low",
          proposed_team: "unknown",
          reasons: [reason],
          evidence_references: [
            { fact_id: "F001", explains: "Reported outcome" },
          ],
          unknowns: incomplete ? ["Caller not verified"] : [],
          recommended_next_questions: [],
          human_review_required: true,
          severity_explanation: reason,
          severity_rubric: ungrounded
            ? null
            : {
                citation:
                  "incident-management.md — 2. Severity ladder (External policy template)",
                source_url: "https://example.com/incident-management.md",
              },
          root_cause: { status: "hypothesis", explanation: reason },
        },
      }),
    );
  });
  peer.listen(0, "127.0.0.1");
  await once(peer, "listening");
  const address = peer.address();
  assert(address && typeof address === "object");
  const app = await buildApp(
    ":memory:",
    undefined,
    "http://127.0.0.1:" + address.port,
  );
  try {
    const descriptions = [
      "I confirmed this was my own test. No access was granted.",
      "The person is still unverified.",
      "My report is resolved but the tool has no rubric.",
    ];
    const tickets = [];
    for (const [index, description] of descriptions.entries()) {
      const created = await app.inject({
        method: "POST",
        url: "/api/v1/reports",
        headers: { "idempotency-key": "grounded-fixture-" + index },
        payload: {
          employeeId: "demo-employee",
          description,
          language: "english",
          incidentType: "mistaken_report",
          confirmed: true,
        },
      });
      assert.equal(created.statusCode, 201);
      tickets.push(created.json().id);
    }
    async function detail(id: string) {
      return (await app.inject("/api/v1/reports/" + id + "?view=admin")).json();
    }
    let reports = await Promise.all(tickets.map(detail));
    for (
      let index = 0;
      index < 60 &&
      reports.some((report) => report.triage?.status === "pending");
      index++
    ) {
      await delay(100);
      reports = await Promise.all(tickets.map(detail));
    }
    assert.deepEqual(
      reports.map((report) => report.triage.status),
      ["completed", "completed", "completed"],
    );
    assert.deepEqual(
      reports.map((report) => report.status),
      ["closed", "submitted", "submitted"],
    );
    const first = reports[0];
    assert.match(first.autoClosure.reason, /mistake corroborated/);
    assert.equal(
      first.audit.filter(
        (event: { action: string }) => event.action === "automatic_closure",
      ).length,
      1,
    );
    assert.equal(first.triage.result.proposal.root_cause.status, "hypothesis");
    const dashboard = (await app.inject("/api/v1/dashboard")).json();
    assert.equal(dashboard.metrics.automaticallyClosed, 1);
    assert.equal(dashboard.metrics.closed, 1);
    assert.equal(dashboard.metrics.closeSampleSize, 1);
    const reopened = await app.inject({
      method: "PATCH",
      url: "/api/v1/reports/" + first.id + "/status",
      payload: { expectedVersion: first.version, status: "in_review" },
    });
    assert.equal(reopened.statusCode, 200);
    const after = await detail(first.id);
    assert.equal(after.status, "in_review");
    assert.equal(after.autoClosure, undefined);
    const refreshed = (await app.inject("/api/v1/dashboard")).json();
    assert.equal(refreshed.metrics.automaticallyClosed, 0);
    assert.equal(refreshed.metrics.closed, 0);
  } finally {
    await app.close();
    peer.close();
    await once(peer, "close");
  }
});

test("historical assessments and confirmed severity persist across restarts without API RAG configuration", async () => {
  const previousRag = process.env.RAG_ENABLED;
  delete process.env.RAG_ENABLED;
  const directory = await mkdtemp(join(tmpdir(), "anuvach-historical-"));
  const filename = join(directory, "api.sqlite");
  let peerCalls = 0;
  const peer = createServer(async (request, response) => {
    peerCalls++;
    let body = "";
    for await (const chunk of request) body += chunk;
    const { report_id } = JSON.parse(body);
    const reason = {
      text: "The report does not establish a cause.",
      fact_ids: ["F001"],
    };
    response.setHeader("Content-Type", "application/json");
    response.end(
      JSON.stringify({
        taskId: "historical-assessment",
        responder: "Gemini responder",
        latencyMs: 1,
        proposal: {
          proposal_id: "historical-" + report_id,
          report_id,
          report_revision: 1,
          incident_type: "other",
          proposed_severity: "unassessed",
          proposed_team: "unknown",
          reasons: [reason],
          evidence_references: [
            { fact_id: "F001", explains: "Original statement." },
          ],
          unknowns: ["Cause"],
          recommended_next_questions: [],
          human_review_required: true,
          severity_explanation: reason,
          root_cause: { status: "undetermined", explanation: reason },
        },
      }),
    );
  });
  peer.listen(0, "127.0.0.1");
  await once(peer, "listening");
  const address = peer.address();
  assert(address && typeof address === "object");
  let app = await buildApp(filename);
  try {
    const created = await app.inject({
      method: "POST",
      url: "/api/v1/reports",
      headers: { "idempotency-key": "historical-fixture" },
      payload: {
        employeeId: "demo-employee",
        description: "My laptop went missing.",
        incidentType: "other",
        language: "english",
        confirmed: true,
        appName: "",
        evidenceNotes: "",
        observations: [],
      },
    });
    assert.equal(created.statusCode, 201);
    const path = "/api/v1/reports/" + created.json().id;
    await app.close();
    app = await buildApp(
      filename,
      undefined,
      "http://127.0.0.1:" + address.port,
    );
    const original = (await app.inject(path + "?view=admin")).json();
    assert.equal(original.assessment, undefined);
    assert.equal(peerCalls, 0);
    const [result, concurrent] = await Promise.all([
      app.inject(path + "?view=admin&assess=true"),
      app.inject(path + "?view=admin&assess=true"),
    ]);
    assert.equal(concurrent.statusCode, 200);
    await app.inject(path + "?view=admin&assess=true");
    assert.equal(peerCalls, 1);
    assert.equal(result.statusCode, 200);
    const assessed = result.json();
    assert.equal(
      assessed.assessment.result.proposal.root_cause.status,
      "undetermined",
    );
    assert.equal(
      assessed.assessment.evidence[0].text,
      "My laptop went missing.",
    );
    assert.equal(assessed.version, original.version + 1);
    assert.equal(assessed.status, original.status);
    assert.equal(assessed.audit.at(-1).action, "assessment_completed");
    await app.close();
    app = await buildApp(filename);
    const restored = (
      await app.inject(path + "?view=admin&assess=true")
    ).json();
    assert.deepEqual(restored.assessment, assessed.assessment);
    assert.equal(peerCalls, 1);
    const employee = (await app.inject(path)).json();
    assert.equal(employee.assessment, undefined);
    const reviewed = await app.inject({
      method: "POST",
      url: path + "/severity-review",
      payload: { expectedVersion: assessed.version, severity: "high" },
    });
    assert.equal(reviewed.statusCode, 200);
    assert.equal(reviewed.json().reviewedSeverity, "high");
    await app.close();
    app = await buildApp(filename);
    const queue = (await app.inject("/api/v1/reports")).json();
    assert.deepEqual(
      queue.find((row: { id: string }) => row.id === original.id).queueSeverity,
      { severity: "high", source: "reviewed" },
    );
  } finally {
    await app.close();
    peer.close();
    await once(peer, "close");
    await rm(directory, { recursive: true, force: true });
    if (previousRag === undefined) delete process.env.RAG_ENABLED;
    else process.env.RAG_ENABLED = previousRag;
  }
});

test("missing assessment service is explicit and manual severity remains durable", async () => {
  const directory = await mkdtemp(join(tmpdir(), "anuvach-manual-severity-"));
  const filename = join(directory, "api.sqlite");
  let app = await buildApp(filename);
  try {
    const created = await app.inject({
      method: "POST",
      url: "/api/v1/reports",
      headers: { "idempotency-key": "manual-severity" },
      payload: {
        employeeId: "demo-employee",
        description: "An unexpected caller requested my password.",
        incidentType: "voice_phishing",
        language: "english",
        confirmed: true,
      },
    });
    const id = created.json().id;
    const path = "/api/v1/reports/" + id;
    const detail = (await app.inject(path + "?view=admin&assess=true")).json();
    assert.equal(detail.assessmentFailure, "not_configured");
    assert.equal(detail.assessment, undefined);
    const saved = await app.inject({
      method: "POST",
      url: path + "/severity-review",
      payload: { expectedVersion: detail.version, severity: "moderate" },
    });
    assert.equal(saved.statusCode, 200);
    assert.deepEqual(saved.json().queueSeverity, {
      severity: "moderate",
      source: "reviewed",
    });
    const conflict = await app.inject({
      method: "POST",
      url: path + "/severity-review",
      payload: { expectedVersion: detail.version, severity: "low" },
    });
    assert.equal(conflict.statusCode, 409);
    await app.close();
    app = await buildApp(filename);
    const restored = (await app.inject(path + "?view=admin")).json();
    assert.equal(restored.reviewedSeverity, "moderate");
    assert.equal(restored.audit.at(-1).action, "severity-review");
  } finally {
    await app.close();
    await rm(directory, { recursive: true, force: true });
  }
});
