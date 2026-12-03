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
    res.statusCode = add && seen.filter((u) => u === req.url).length > 1 ? 409 : 200;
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
  const send = (method: "GET" | "POST" | "PATCH", url: string, token: string, payload?: object) =>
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
      assert.equal((await send(method, url, "employee", method !== "GET" ? upload : undefined)).statusCode, 403);
    assert.equal(seen.length, 0);
    assert.equal((await send("GET", "", "admin")).json().documents[0].id, "upload-1");
    assert.equal((await send("GET", "/upload-1", "admin")).json().sections.length, 1);
    assert.equal((await send("PATCH", "/upload-1", "admin", { active: "no" })).statusCode, 400);
    assert.equal((await send("PATCH", "/upload-1", "admin", { active: false })).statusCode, 200);
    assert.ok(seen.at(-1)!.endsWith("/status"));
    for (const bad of [{ filename: "../x.md" }, { filename: "x.exe" }, { kind: "public" }])
      assert.equal((await send("POST", "", "admin", { ...upload, ...bad })).statusCode, 400);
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
