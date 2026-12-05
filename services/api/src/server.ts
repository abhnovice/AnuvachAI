import { getFirestore } from "firebase-admin/firestore";
import { buildApp } from "./app.js";
import { deskAccess, firebaseAccess, firebaseApp } from "./auth.js";
import { firestoreStore } from "./report-store.js";
import { securityDesk } from "./security-desk.js";

const protectedTrial =
  Boolean(process.env.K_SERVICE) ||
  process.env.FIREBASE_PROJECT_ID !== undefined;
const options = protectedTrial
  ? {
      access: firebaseAccess(),
      deskAccess: deskAccess(),
      store: firestoreStore(getFirestore(firebaseApp())),
      securityDesk: securityDesk(),
    }
  : undefined;
const app = await buildApp(undefined, undefined, undefined, options);
await app.listen({
  port: Number(process.env.PORT ?? 3000),
  host: process.env.HOST ?? "127.0.0.1",
});
console.log("Anuvach API listening");
