import assert from "node:assert/strict";
import { createServer } from "node:http";
import type { AddressInfo } from "node:net";
import { test } from "node:test";
import { buildApp } from "../src/app.js";

const recommendation = {
  title: "Ask where a lost laptop was last seen",
  priority: "high",
  change_type: "add_section",
  policy_title: "lost-or-stolen-device-sop.md",
  section: "Report a lost or stolen laptop, phone or device",
  finding: "The team had to ask for the location.",
  proposed_text: "## Last seen\nSay where you last had it.",
  details_to_gather: ["Where the device was last seen"],
  evidence_ticket_ids: ["placeholder"],
};

test("policy recommendations send resolved tickets with their notes to the agent", async () => {
  const sent: { url: string; body: any }[] = [];
  const bridge = createServer((req, res) => {
    let raw = "";
    req.on("data", (chunk) => (raw += chunk));
    req.on("end", () => {
      sent.push({ url: req.url!, body: raw ? JSON.parse(raw) : null });
      res.setHeader("content-type", "application/json");
      if (req.url === "/internal/admin/policy-recommendations") {
        const id = JSON.parse(raw).tickets[0].id;
        res.end(
          JSON.stringify({
            summary: "One gap.",
            recommendations: [{ ...recommendation, evidence_ticket_ids: [id] }],
          }),
        );
      } else {
        res.statusCode = 503;
        res.end("{}");
      }
    });
  });
  await new Promise<void>((done) => bridge.listen(0, "127.0.0.1", done));
  const base = `http://127.0.0.1:${(bridge.address() as AddressInfo).port}`;
  const app = await buildApp(":memory:", undefined, base);
  const recommend = () =>
    app.inject({
      method: "POST",
      url: "/api/v1/admin/policy-recommendations",
      payload: { language: "hi" },
    });

  // Nothing resolved yet: no model call.
  assert.deepEqual((await recommend()).json(), {
    ticketCount: 0,
    summary: "",
    recommendations: [],
  });
  assert.equal(
    sent.filter((s) => s.url.includes("policy-recommendations")).length,
    0,
  );

  const report = (
    await app.inject({
      method: "POST",
      url: "/api/v1/reports",
      headers: { "idempotency-key": "policy-rec-1" },
      payload: {
        employeeId: "demo-employee",
        description: "I lost my work laptop at the client site in Pune.",
        language: "english",
        incidentType: "other",
        confirmed: true,
      },
    })
  ).json();
  const version = async () =>
    (
      await app.inject({
        method: "GET",
        url: `/api/v1/reports/${report.id}?view=admin`,
      })
    ).json().version as number;
  await app.inject({
    method: "POST",
    url: `/api/v1/reports/${report.id}/notes`,
    payload: {
      expectedVersion: await version(),
      text: "Asked for the last location twice before the device was locked.",
    },
  });
  const closed = await app.inject({
    method: "PATCH",
    url: `/api/v1/reports/${report.id}/status`,
    payload: { expectedVersion: await version(), status: "closed" },
  });
  assert.equal(closed.json().status, "closed");

  const response = await recommend();
  assert.equal(response.statusCode, 200);
  const body = response.json();
  assert.equal(body.ticketCount, 1);
  assert.equal(body.recommendations[0].evidence_ticket_ids[0], report.id);
  const call = sent.find((s) => s.url === "/internal/admin/policy-recommendations")!;
  assert.equal(call.body.language, "Hindi");
  assert.equal(call.body.tickets[0].id, report.id);
  assert.match(call.body.tickets[0].description, /client site in Pune/);
  assert.deepEqual(call.body.tickets[0].resolution_notes, [
    "Asked for the last location twice before the device was locked.",
  ]);

  await app.close();
  bridge.close();
});
