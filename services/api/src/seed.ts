import { buildApp } from "./app.js";
import { seedDemo } from "./demo-data.js";
const app = await buildApp();
for (const [key, incidentType, description] of [
  [
    "seed-support-call",
    "support_call",
    "Sample case: a caller claiming to be IT support asked me to install a remote-access app and share a session code. I ended the call.",
  ],
  [
    "seed-mistaken-report",
    "mistaken_report",
    "Sample case: I reported an unexpected support message, then recognised my own scheduled helpdesk request. Please review.",
  ],
]) {
  const response = await app.inject({
    method: "POST",
    url: "/api/v1/reports",
    headers: { "idempotency-key": key },
    payload: {
      employeeId: "demo-employee",
      description,
      language: "english",
      incidentType,
      confirmed: true,
    },
  });
  // An earlier seed used different wording under the same key.
  if (response.statusCode === 409) continue;
  if (response.statusCode >= 400) throw new Error(response.body);
  console.log(response.json().id);
}
await app.close();
console.log(await seedDemo(process.env.DB_PATH ?? "anuvach.sqlite"));
