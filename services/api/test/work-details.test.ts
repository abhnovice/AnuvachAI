import assert from "node:assert/strict";
import { test } from "node:test";
import { createServer } from "node:http";
import { once } from "node:events";
import { mkdtempSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { buildApp } from "../src/app.js";
import { analyze } from "../src/agents.js";
import type { Report } from "../src/contracts.js";

const payload = {
  employeeId: "demo-employee",
  description: "A synthetic suspicious support call",
  language: "english",
  incidentType: "support_call",
  confirmed: true,
};

test("work details are validated, stored with the report and optional", async () => {
  const app = await buildApp(
    join(mkdtempSync(join(tmpdir(), "anuvach-")), "test.sqlite"),
  );
  const create = (key: string, workDetails?: unknown) =>
    app.inject({
      method: "POST",
      url: "/api/v1/reports",
      headers: { "idempotency-key": key },
      payload: { ...payload, workDetails },
    });
  const workDetails = { department: "Finance", device: "Laptop" };
  const saved = await create("details-1", workDetails);
  assert.equal(saved.statusCode, 201);
  assert.deepEqual(saved.json().facts.workDetails, workDetails);
  assert.equal((await create("details-2")).statusCode, 201);
  for (const invalid of [{ name: "Asha" }, { device: "x".repeat(101) }])
    assert.equal((await create("details-3", invalid)).statusCode, 400);
  await app.close();
});

test("triage receives work details as one employee statement", async () => {
  let facts: { text: string; source: string }[] = [];
  const peer = createServer(async (request, response) => {
    let body = "";
    for await (const chunk of request) body += chunk;
    facts = JSON.parse(body).facts;
    response.writeHead(503).end("{}");
  });
  peer.listen(0, "127.0.0.1");
  await once(peer, "listening");
  const address = peer.address();
  assert(address && typeof address === "object");
  await assert.rejects(
    analyze(`http://127.0.0.1:${address.port}`, {
      id: "ANV-1",
      createdAt: new Date().toISOString(),
      facts: {
        ...payload,
        appName: "",
        evidenceNotes: "",
        observations: [],
        workDetails: { department: "Finance", jobRole: "Accountant" },
      },
    } as unknown as Report),
  );
  assert.equal(facts.length, 2);
  assert.equal(facts[1].source, "employee_statement");
  assert.equal(
    facts[1].text,
    "Work details from the employee's profile. Department: Finance; Job role: Accountant",
  );
  peer.close();
});
