import type { FastifyInstance } from "fastify";
import { z } from "zod";
import { fail } from "./report-store.js";

const document = z.object({
  id: z.string(),
  title: z.string(),
  source_type: z.string(),
  issuer: z.string().nullable(),
  source_url: z.string().nullable(),
  applicability: z.string().nullable(),
  status: z.string(),
  added_on: z.string().nullable(),
  passages: z.number(),
  indexed: z.number(),
  searchable: z.boolean(),
});
const documentDetail = document.extend({
  sections: z.array(
    z.object({
      id: z.string(),
      heading: z.string().nullable(),
      text: z.string(),
      indexed: z.boolean(),
    }),
  ),
});
const upload = z
  .object({
    filename: z
      .string()
      .trim()
      .max(200)
      .regex(/^[^/\\\p{Cc}]+\.(pdf|docx|md|txt)$/iu),
    kind: z.enum(["company_policy", "external_template"]),
    issuer: z.string().trim().min(1).max(120),
    data: z.string().min(1).max(7_000_000),
  })
  .strict();

// Routes sit under /api/v1/admin/, which registerAccess limits to administrators.
export function registerKnowledge(app: FastifyInstance, agentBase?: string) {
  async function call<T>(
    action: string,
    schema: z.ZodType<T>,
    body: unknown = {},
    timeout = 15_000,
  ): Promise<T> {
    if (!agentBase) fail(503, "The knowledge base is not connected.");
    let response: Response;
    let output: unknown;
    try {
      response = await fetch(
        new URL("/internal/admin/knowledge/" + action, agentBase),
        {
          method: "POST",
          headers: { "Content-Type": "application/json" },
          body: JSON.stringify(body),
          signal: AbortSignal.timeout(timeout),
        },
      );
      output = await response.json();
    } catch {
      fail(503, "The knowledge base did not respond. Refresh and try again.");
    }
    if (!response.ok) {
      const detail = (output as { detail?: unknown } | null)?.detail;
      fail(
        response.status >= 500 ? 503 : response.status,
        typeof detail === "string" ? detail : "The request was not accepted.",
      );
    }
    const parsed = schema.safeParse(output);
    if (!parsed.success)
      fail(503, "The knowledge base returned an unexpected response.");
    return parsed.data;
  }

  app.get("/api/v1/admin/knowledge", () =>
    call("list", z.object({ documents: z.array(document) })),
  );
  app.get<{ Params: { id: string } }>("/api/v1/admin/knowledge/:id", (req) =>
    call("read", documentDetail, { id: req.params.id }),
  );
  app.patch<{ Params: { id: string } }>("/api/v1/admin/knowledge/:id", (req) =>
    call("status", documentDetail, {
      id: req.params.id,
      ...z.object({ active: z.boolean() }).strict().parse(req.body),
    }),
  );
  app.post(
    "/api/v1/admin/knowledge",
    { bodyLimit: 8 * 1024 * 1024 },
    async (req, reply) => {
      const created = await call(
        "add",
        documentDetail,
        upload.parse(req.body),
        30_000,
      );
      return reply.code(201).send(created);
    },
  );
  // Firebase Hosting ends requests after 60 seconds; indexing resumes on retry.
  app.post("/api/v1/admin/knowledge/index", () =>
    call(
      "index",
      z.object({ embedded: z.number(), failed: z.number() }),
      {},
      55_000,
    ),
  );
}
