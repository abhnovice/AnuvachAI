import assert from "node:assert/strict";
import { test } from "node:test";
import { buildApp } from "../src/app.js";
import { deskReply } from "../src/security-desk.js";

test("desk replies use the last text event and ignore tool calls and thoughts", () => {
  const stream = [
    'data: {"content":{"parts":[{"function_call":{"name":"list_incidents"}}]}}',
    "data: not json",
    'data: {"content":{"parts":[{"text":"Planning","thought":true}]}}',
    'data: {"content":{"parts":[{"text":"Handle ANV-1 first."}]}}',
    "",
  ].join("\n");
  assert.equal(deskReply(stream), "Handle ANV-1 first.");
  assert.throws(() => deskReply('data: {"error_code":"x"}'));
  assert.throws(() => deskReply(""));
});

test("the console assistant asks the Security Desk first and falls back when it fails", async () => {
  const prompts: string[] = [];
  let working = true;
  const app = await buildApp(":memory:", undefined, "", {
    securityDesk: async (prompt) => {
      prompts.push(prompt);
      if (!working) throw new Error("down");
      return "Handle ANV-1 first.";
    },
  });
  const ask = () =>
    app.inject({
      method: "POST",
      url: "/api/v1/admin/assistant",
      payload: {
        message: "What should I handle first?",
        history: [{ role: "user", text: "Hello" }],
        view: "dashboard",
        ticketId: "ANV-demo-1",
        language: "hi",
      },
    });
  try {
    const answered = await ask();
    assert.equal(answered.statusCode, 200);
    assert.deepEqual(answered.json(), {
      reply: "Handle ANV-1 first.",
      source: "security_desk",
    });
    assert.match(prompts[0], /Question: What should I handle first\?/);
    assert.match(prompts[0], /ticket ANV-demo-1/);
    assert.match(prompts[0], /code "hi"/);
    assert.match(prompts[0], /Administrator earlier: Hello/);
    working = false;
    // No workspace assistant is configured here, so the fallback reports unavailable.
    assert.equal((await ask()).statusCode, 503);
    assert.equal(prompts.length, 2);
  } finally {
    await app.close();
  }
});
