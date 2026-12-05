import { GoogleAuth } from "google-auth-library";

/** Asks the Security Desk agent on Agent Runtime and returns its answer. */
export type SecurityDesk = (message: string) => Promise<string>;

const ENGINE =
  /^projects\/[^/]+\/locations\/([a-z0-9-]+)\/reasoningEngines\/[0-9]+$/;

/**
 * The same read-only agent that is registered in the Gemini Enterprise app.
 * The API has already checked the administrator, so every console request uses one
 * user ID, which must be on the agent's SECURITY_DESK_ALLOWED_USERS list.
 */
export function securityDesk(): SecurityDesk | undefined {
  const engine = process.env.SECURITY_DESK_ENGINE?.trim();
  if (!engine) return undefined;
  const location = ENGINE.exec(engine)?.[1];
  if (!location)
    throw new Error(
      "SECURITY_DESK_ENGINE must be projects/…/locations/…/reasoningEngines/…",
    );
  const url = `https://${location}-aiplatform.googleapis.com/v1/${engine}:streamQuery?alt=sse`;
  const user = process.env.SECURITY_DESK_USER?.trim() || "anuvach-console";
  const auth = new GoogleAuth({
    scopes: "https://www.googleapis.com/auth/cloud-platform",
  });
  return async (message) => {
    const token = await auth.getAccessToken();
    const response = await fetch(url, {
      method: "POST",
      headers: {
        authorization: `Bearer ${token}`,
        "content-type": "application/json",
      },
      body: JSON.stringify({
        class_method: "async_stream_query",
        input: { user_id: user, message },
      }),
      signal: AbortSignal.timeout(45_000),
    });
    if (!response.ok)
      throw new Error(`Security Desk returned ${response.status}`);
    return deskReply(await response.text());
  };
}

/** Each line is one agent event. The answer is the text of the last event with text. */
export function deskReply(stream: string): string {
  let reply = "";
  for (const line of stream.split("\n")) {
    const data = line.replace(/^data:\s*/, "").trim();
    if (!data) continue;
    let event: any;
    try {
      event = JSON.parse(data);
    } catch {
      continue;
    }
    if (event?.error || event?.error_code || event?.error_message)
      throw new Error("Security Desk failed");
    const text = ((event?.content?.parts ?? []) as any[])
      .filter((part) => typeof part?.text === "string" && !part.thought)
      .map((part) => part.text)
      .join("")
      .trim();
    if (text) reply = text;
  }
  if (!reply) throw new Error("Security Desk gave no answer");
  return reply.slice(0, 2000);
}
