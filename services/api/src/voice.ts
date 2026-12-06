import type { FastifyInstance } from "fastify";
import { randomUUID } from "node:crypto";
import { z } from "zod";
import { agentLanguage, reportingContext } from "./agents.js";

const voiceDraft = z.object({
  description: z.string().trim().min(10).max(5000),
  app_name: z.string().max(200),
  evidence_notes: z.string().max(5000),
  incident_type: z.enum([
    "support_call",
    "suspicious_message",
    "mistaken_report",
    "other",
  ]),
  unknowns: z.array(z.string().max(500)).max(12),
});

export function registerVoice(app: FastifyInstance, agentBase?: string) {
  let activeStreams = 0;
  // A brief reconnect must not introduce the same image or typed turn twice.
  const forwarded = new Map<string, number>();
  const turnId = z.uuid();
  const attachment = z
    .object({
      mimeType: z.enum([
        "image/jpeg",
        "image/png",
        "image/webp",
        "video/mp4",
        "video/quicktime",
        "application/pdf",
      ]),
      data: z
        .string()
        .min(4)
        .max(4 * Math.ceil((8 * 1024 * 1024) / 3)),
    })
    .strict();
  app.get(
    "/api/v1/reporting/voice/stream",
    {
      websocket: true,
      preValidation: async (request, reply) => {
        agentLanguage.parse((request.query as { language?: string }).language);
        if (!agentBase || activeStreams >= 8)
          return reply
            .code(503)
            .send({ error: "Voice unavailable. Continue with text." });
      },
    },
    (client, request) => {
      if (activeStreams >= 8) {
        client.close(1013);
        return;
      }
      activeStreams++;
      const { language, ticketDraft, voice } = request.query as {
        language: string;
        voice?: string;
        ticketDraft?: string;
      };
      const url = new URL("/api/live", agentBase);
      url.protocol = "ws:";
      url.search = new URLSearchParams({
        language,
        preview: "1",
        ...(ticketDraft === "1" ? { ticket_draft: "1" } : {}),
        ...(voice === "female" || voice === "male" ? { voice } : {}),
      }).toString();
      const agent = new WebSocket(url);
      const started = performance.now();
      let firstUpload: number | undefined;
      let sawAudio = false;
      let ready = false;
      let restoreAvailable = false;
      let restored = false;
      let ended = false;
      let closed = false;
      let idle: NodeJS.Timeout | undefined;
      const expiry = setTimeout(() => close(4001), 240_000);
      function close(code = 1011) {
        if (closed) return;
        closed = true;
        activeStreams--;
        clearTimeout(expiry);
        clearTimeout(idle);
        agent.close();
        client.close(code);
      }
      function touch() {
        clearTimeout(idle);
        idle = setTimeout(() => close(4001), 25_000);
      }
      touch();
      client.on("close", () => close(1000));
      client.on("error", () => close());
      agent.addEventListener("close", () => close());
      agent.addEventListener("error", () => close());
      client.on("message", (data, binary) => {
        if (!ready || ended) return close();
        if (agent.bufferedAmount > 32_000) {
          // Microphone packets are realtime and should not queue behind an image.
          if (binary) return;
          return close(1013);
        }
        if (!Buffer.isBuffer(data)) return close(1003);
        if (
          binary &&
          data.length > 0 &&
          data.length <= 3200 &&
          data.length % 2 === 0
        ) {
          firstUpload ??= performance.now() - started;
          agent.send(
            JSON.stringify({ type: "audio", data: data.toString("base64") }),
          );
        } else if (!binary && data.toString() === "greet") {
          agent.send(JSON.stringify({ type: "greet" }));
        } else if (
          !binary &&
          ticketDraft === "1" &&
          data.length <= 12 * 1024 * 1024 &&
          data.toString().startsWith("{")
        ) {
          try {
            const message = z
              .union([
                z
                  .object({
                    text: z.string().trim().min(1).max(5000),
                    id: turnId.optional(),
                    attachment: attachment.optional(),
                  })
                  .strict(),
                z
                  .object({
                    context: reportingContext,
                    quiet: z.literal(true).optional(),
                  })
                  .strict(),
              ])
              .parse(JSON.parse(data.toString()));
            if ("text" in message) {
              if (message.id) {
                const key = JSON.stringify([
                  request.identity?.uid ?? null,
                  message.id,
                ]);
                const now = Date.now();
                for (const [oldKey, expires] of forwarded) {
                  if (expires > now && forwarded.size < 2048) break;
                  forwarded.delete(oldKey);
                }
                if (forwarded.has(key)) {
                  client.send(
                    JSON.stringify({ type: "turn_duplicate", id: message.id }),
                  );
                  return;
                }
                agent.send(JSON.stringify({ type: "text", ...message }));
                forwarded.set(key, now + 300_000);
                client.send(
                  JSON.stringify({ type: "turn_accepted", id: message.id }),
                );
              } else {
                agent.send(JSON.stringify({ type: "text", ...message }));
              }
            } else {
              if (!restoreAvailable || restored) return close(1003);
              restored = true;
              agent.send(JSON.stringify({ type: "restore", ...message }));
            }
          } catch {
            return close(1003);
          }
        } else if (!binary && data.toString() === "end") {
          ended = true;
          agent.send(JSON.stringify({ type: "finish" }));
        } else if (!binary && data.toString() === "pause") {
          // The employee stopped recording but the conversation stays open.
          agent.send(JSON.stringify({ type: "audio_end" }));
        } else {
          return close(1003);
        }
        touch();
      });
      agent.addEventListener("message", ({ data }) => {
        if (closed) return;
        if (
          typeof data !== "string" ||
          data.length > 256_000 ||
          client.bufferedAmount > 256_000
        )
          return close();
        try {
          const {
            type,
            state,
            role,
            text,
            partial,
            mime_type,
            data: audio,
            message,
            input_to_audio_ms,
            voice_cues,
            voice_context,
            voice_media,
            voice_documents,
            draft,
            typed,
            title,
          } = JSON.parse(data);
          if (type === "state" && state === "Microphone stream open") {
            ready = true;
            restoreAvailable = voice_context === true;
            client.send(
              JSON.stringify({
                type: "state",
                state: "ready",
                ...(voice_cues === true ? { voice_cues: true } : {}),
                ...(restoreAvailable ? { voice_context: true } : {}),
                ...(voice_media === true ? { voice_media: true } : {}),
                ...(voice_documents === true ? { voice_documents: true } : {}),
              }),
            );
          } else if (type === "ticket_draft") {
            const parsed = voiceDraft.safeParse(draft);
            if (ticketDraft === "1" && parsed.success) {
              client.send(JSON.stringify({
                type,
                draft: parsed.data,
                ...(typed === true ? { typed: true } : {}),
              }));
            }
          } else if (type === "chat_title") {
            const parsed = z.string().trim().min(1).max(128).safeParse(title);
            if (ticketDraft === "1" && parsed.success) {
              client.send(JSON.stringify({ type, title: parsed.data }));
            }
          } else {
            if (type === "audio" && firstUpload !== undefined && !sawAudio) {
              client.send(
                JSON.stringify({
                  type: "timing",
                  input_to_audio_ms,
                  proxy_first_upload_ms: Math.round(firstUpload),
                  proxy_first_audio_ms: Math.round(performance.now() - started),
                }),
              );
              sawAudio = true;
            }
            client.send(
              JSON.stringify({
                type,
                state,
                role,
                text,
                partial,
                mime_type,
                data: audio,
                message,
              }),
            );
          }
          touch();
        } catch {
          close();
        }
      });
    },
  );
  const sessions = new Map<
    string,
    { socket: WebSocket; events: unknown[]; touched: number; owner?: string }
  >();
  const expiry = setInterval(() => {
    for (const [id, session] of sessions) {
      if (Date.now() - session.touched > 15_000) {
        session.socket.close();
        sessions.delete(id);
      }
    }
  }, 5000);
  expiry.unref();
  app.addHook("onClose", async () => {
    clearInterval(expiry);
    for (const session of sessions.values()) session.socket.close();
    sessions.clear();
  });

  // The employee app's reporting voice, and the admin console's Security Desk voice.
  // Admin routes are admin-only through the /api/v1/admin/ prefix (see auth.ts).
  const routes = [
    {
      prefix: "/api/v1/reporting/voice",
      path: "/api/live",
      query: (id: string) => ({ session_id: id, preview: "1" }),
    },
    {
      prefix: "/api/v1/admin/assistant/voice",
      path: "/api/desk/live",
      query: (_id: string) => ({}),
    },
  ];
  for (const route of routes) {
    app.post(route.prefix, async (request, reply) => {
      const { language } = z
        .object({ language: agentLanguage })
        .strict()
        .parse(request.body);
      if (!agentBase || sessions.size >= 8)
        return reply
          .code(503)
          .send({ error: "Voice unavailable. Continue with text." });
      const id = randomUUID();
      const url = new URL(route.path, agentBase);
      url.protocol = "ws:";
      url.search = new URLSearchParams({
        language,
        ...route.query(id),
      }).toString();
      const socket = new WebSocket(url);
      const session = {
        socket,
        events: [] as unknown[],
        touched: Date.now(),
        owner: request.identity?.uid,
      };
      let failed = false;
      const disconnect = () => {
        if (failed) return;
        failed = true;
        session.events = [
          {
            type: "error",
            message: "Voice disconnected. Start again or continue with text.",
          },
        ];
      };
      socket.addEventListener("close", disconnect);
      socket.addEventListener("error", disconnect);
      socket.addEventListener("message", ({ data }) => {
        if (failed || typeof data !== "string") return;
        if (data.length > 256_000 || session.events.length >= 100) {
          disconnect();
          socket.close();
          return;
        }
        try {
          const event = JSON.parse(data);
          // Preview sessions never forward standalone draft or report identifiers.
          const {
            type,
            state,
            role,
            text,
            partial,
            mime_type,
            data: audio,
            message,
          } = event;
          if (state === "interrupted") {
            session.events = session.events.filter(
              (item) => (item as { type: string }).type !== "audio",
            );
          }
          session.events.push({
            type,
            state,
            role,
            text,
            partial,
            mime_type,
            data: audio,
            message,
          });
        } catch {
          disconnect();
          socket.close();
        }
      });
      sessions.set(id, session);
      const ready = await new Promise<boolean>((resolve) => {
        const timeout = setTimeout(() => resolve(false), 3000);
        const done = (opened: boolean) => {
          clearTimeout(timeout);
          resolve(opened);
        };
        socket.addEventListener("open", () => done(true), { once: true });
        socket.addEventListener("error", () => done(false), { once: true });
        socket.addEventListener("close", () => done(false), { once: true });
      });
      if (!ready) {
        socket.close();
        sessions.delete(id);
        return reply
          .code(503)
          .send({ error: "Voice unavailable. Continue with text." });
      }
      return { id };
    });

    app.post<{ Params: { id: string } }>(
      `${route.prefix}/:id`,
      async (request, reply) => {
        const body = z
          .object({
            frames: z.array(z.base64().max(4600)).max(8).default([]),
            end: z.boolean().default(false),
          })
          .strict()
          .parse(request.body);
        const session = sessions.get(request.params.id);
        if (!session || session.owner !== request.identity?.uid)
          return reply.code(404).send({
            error: "Voice session ended. Start again or continue with text.",
          });
        session.touched = Date.now();
        if (session.socket.readyState === WebSocket.OPEN) {
          for (const data of body.frames)
            session.socket.send(JSON.stringify({ type: "audio", data }));
          if (body.end)
            session.socket.send(JSON.stringify({ type: "audio_end" }));
        }
        return { events: session.events.splice(0) };
      },
    );

    app.delete<{ Params: { id: string } }>(
      `${route.prefix}/:id`,
      async (request, reply) => {
        const session = sessions.get(request.params.id);
        if (session && session.owner === request.identity?.uid) {
          session.socket.close();
          sessions.delete(request.params.id);
        }
        return reply.code(204).send();
      },
    );
  }
}
