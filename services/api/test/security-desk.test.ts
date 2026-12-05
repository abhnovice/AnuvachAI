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

test("admin voice relays audio to the desk Live endpoint and returns its events", async () => {
  const Fastify = (await import("fastify")).default;
  const websocket = (await import("@fastify/websocket")).default;
  const agents = Fastify();
  await agents.register(websocket);
  const received: string[] = [];
  let path = "";
  agents.get("/api/desk/live", { websocket: true }, (socket, request) => {
    path = request.url;
    socket.on("message", (data: Buffer) => {
      received.push(JSON.parse(data.toString()).type);
      socket.send(
        JSON.stringify({
          type: "transcript",
          role: "agent",
          text: "Handle ANV-1 first.",
          partial: false,
          secret: "dropped",
        }),
      );
    });
  });
  await agents.listen({ port: 0, host: "127.0.0.1" });
  const port = (agents.server.address() as { port: number }).port;
  const app = await buildApp(":memory:", undefined, `http://127.0.0.1:${port}`);
  try {
    const start = await app.inject({
      method: "POST",
      url: "/api/v1/admin/assistant/voice",
      payload: { language: "hi" },
    });
    assert.equal(start.statusCode, 200);
    assert.match(path, /^\/api\/desk\/live\?language=hi$/);
    const id = start.json().id;
    await app.inject({
      method: "POST",
      url: `/api/v1/admin/assistant/voice/${id}`,
      payload: { frames: ["AAAA"] },
    });
    let events: unknown[] = [];
    for (let i = 0; i < 50 && !events.length; i++) {
      await new Promise((resolve) => setTimeout(resolve, 20));
      events = (
        await app.inject({
          method: "POST",
          url: `/api/v1/admin/assistant/voice/${id}`,
          payload: {},
        })
      ).json().events;
    }
    assert.deepEqual(received, ["audio"]);
    assert.equal((events[0] as { text: string }).text, "Handle ANV-1 first.");
    assert.equal("secret" in (events[0] as object), false);
    assert.equal(
      (
        await app.inject({
          method: "DELETE",
          url: `/api/v1/admin/assistant/voice/${id}`,
          payload: {},
        })
      ).statusCode,
      204,
    );
  } finally {
    await app.close();
    await agents.close();
  }
});
