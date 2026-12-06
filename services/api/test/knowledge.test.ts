import assert from "node:assert/strict";
import { createServer } from "node:http";
import type { AddressInfo } from "node:net";
import { test } from "node:test";
import { buildApp } from "../src/app.js";

const stored = {
  id: "upload-1",
  title: "IT policy.md",
  source_type: "company_policy",
  issuer: "IT",
  source_url: null,
  applicability: "All staff",
  status: "active",
  added_on: "2026-12-03",
  passages: 1,
  indexed: 0,
  searchable: true,
  sections: [{ id: "c1", heading: "Scope", text: "Text", indexed: false }],
};
const upload = {
  filename: "IT policy.md",
  kind: "company_policy",
  issuer: "IT",
  data: "VGV4dA==",
};

test("knowledge routes are administrator-only, validate uploads and relay errors", async () => {
  const seen: string[] = [];
  const bridge = createServer((req, res) => {
    seen.push(req.url!);
    req.resume();
    const add = req.url!.endsWith("/add");
    res.statusCode =
      add && seen.filter((u) => u === req.url).length > 1 ? 409 : 200;
    res.setHeader("content-type", "application/json");
    res.end(
      JSON.stringify(
        res.statusCode === 409
          ? { detail: "Already exists." }
          : req.url!.endsWith("/list")
            ? { documents: [stored] }
            : stored,
      ),
    );
  });
  await new Promise<void>((done) => bridge.listen(0, "127.0.0.1", done));
  const base = `http://127.0.0.1:${(bridge.address() as AddressInfo).port}`;
  const app = await buildApp(":memory:", undefined, base, {
    access: async (token) => ({
      uid: token,
      role: token === "admin" ? "admin" : "employee",
    }),
  });
  const send = (
    method: "GET" | "POST" | "PATCH",
    url: string,
    token: string,
    payload?: object,
  ) =>
    app.inject({
      method,
      url: "/api/v1/admin/knowledge" + url,
      headers: { authorization: "Bearer " + token },
      payload,
    });
  try {
    for (const [method, url] of [
      ["GET", ""],
      ["GET", "/upload-1"],
      ["POST", ""],
      ["POST", "/index"],
      ["PATCH", "/upload-1"],
    ] as const)
      assert.equal(
        (
          await send(
            method,
            url,
            "employee",
            method !== "GET" ? upload : undefined,
          )
        ).statusCode,
        403,
      );
    assert.equal(seen.length, 0);
    assert.equal(
      (await send("GET", "", "admin")).json().documents[0].id,
      "upload-1",
    );
    assert.equal(
      (await send("GET", "/upload-1", "admin")).json().sections.length,
      1,
    );
    assert.equal(
      (await send("PATCH", "/upload-1", "admin", { active: "no" })).statusCode,
      400,
    );
    assert.equal(
      (await send("PATCH", "/upload-1", "admin", { active: false })).statusCode,
      200,
    );
    assert.ok(seen.at(-1)!.endsWith("/status"));
    for (const bad of [
      { filename: "../x.md" },
      { filename: "x.exe" },
      { kind: "official" },
    ])
      assert.equal(
        (await send("POST", "", "admin", { ...upload, ...bad })).statusCode,
        400,
      );
    assert.equal((await send("POST", "", "admin", upload)).statusCode, 201);
    const duplicate = await send("POST", "", "admin", upload);
    assert.equal(duplicate.statusCode, 409);
    assert.equal(duplicate.json().error, "Already exists.");
  } finally {
    await app.close();
    bridge.close();
  }
});

test("knowledge base reports when no agent service is configured", async () => {
  const app = await buildApp(":memory:", undefined, "");
  try {
    const result = await app.inject("/api/v1/admin/knowledge");
    assert.equal(result.statusCode, 503);
  } finally {
    await app.close();
  }
});

test("desk knowledge routes need the service account and cannot change documents", async () => {
  const seen: string[] = [];
  let searches = 0;
  const passage = {
    passage_id: "p1",
    source_id: "s1",
    title: "Lost device SOP",
    source_type: "company_policy",
    section_ref: "Step 1",
    citation: "Company policy: Lost device SOP, Step 1",
    source_url: null,
    applicability: "All staff",
    relevance: 0.91,
    text: "Report a lost laptop within 1 hour.",
  };
  const bridge = createServer((req, res) => {
    seen.push(req.url!);
    req.resume();
    res.setHeader("content-type", "application/json");
    res.end(
      JSON.stringify(
        req.url!.endsWith("/list")
          ? { documents: [stored] }
          : req.url!.endsWith("/search") && searches++ > 0
            ? { ok: true, status: "found", passages: [passage] }
            : { ok: true, status: "no_match", passages: [] },
      ),
    );
  });
  await new Promise<void>((done) => bridge.listen(0, "127.0.0.1", done));
  const base = `http://127.0.0.1:${(bridge.address() as AddressInfo).port}`;
  const access = async () => ({ uid: "a", role: "both" as const });
  const app = await buildApp(":memory:", undefined, base, {
    access,
    deskAccess: async (token) => {
      if (token === "malformed") throw new Error("bad token");
      return token === "desk";
    },
  });
  const search = (token?: string, payload: object = { question: "otp" }) =>
    app.inject({
      method: "POST",
      url: "/service/v1/knowledge/search",
      headers: token ? { authorization: "Bearer " + token } : {},
      payload,
    });
  for (const token of [undefined, "other", "malformed"])
    assert.equal((await search(token)).statusCode, 401);
  assert.deepEqual(seen, []);
  assert.equal((await search("desk")).json().status, "no_match");
  // Agents on Agent Runtime get every passage field the app's own agent gets.
  assert.deepEqual((await search("desk")).json().passages, [passage]);
  assert.equal((await search("desk", { question: "" })).statusCode, 400);
  const list = await app.inject({
    url: "/service/v1/knowledge",
    headers: { authorization: "Bearer desk" },
  });
  assert.equal(list.json().documents.length, 1);
  const change = await app.inject({
    method: "PATCH",
    url: "/service/v1/knowledge/upload-1",
    headers: { authorization: "Bearer desk" },
    payload: { active: false },
  });
  assert.equal(change.statusCode, 404);
  await app.close();

  const closed = await buildApp(":memory:", undefined, base, { access });
  const missing = await closed.inject({ url: "/service/v1/knowledge" });
  assert.equal(missing.statusCode, 404);
  await closed.close();
  bridge.close();
});
