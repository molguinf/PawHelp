import assert from "node:assert/strict";
import { randomUUID } from "node:crypto";
import { readFile } from "node:fs/promises";

const options = await readFile(new URL("../lib/firebase_options.dart", import.meta.url), "utf8");
const web = options.split("const _web")[1];
const field = (key) => web.match(new RegExp(`${key}: '([^']+)'`))[1];
const project = field("projectId");
const key = field("apiKey");
const auth = "https://identitytoolkit.googleapis.com/v1/accounts";
const root = `https://firestore.googleapis.com/v1/projects/${project}/databases/(default)/documents`;
const caseId = `smoke-${randomUUID()}`;
const caseUrl = `${root}/cases/${caseId}`;
const users = [];
let saved = false;

async function request(url, method, data, token, status = 200) {
  const response = await fetch(url, {
    method, signal: AbortSignal.timeout(20000),
    headers: {
      ...(data && { "Content-Type": "application/json" }),
      ...(token && { Authorization: `Bearer ${token}` }),
    },
    body: data && JSON.stringify(data),
  });
  const result = await response.json();
  assert.equal(response.status, status, result.error?.message);
  return result;
}

async function newAccount() {
  const result = await request(`${auth}:signUp?key=${key}`, "POST", {
    email: `pawhelp-smoke-${randomUUID()}@example.com`,
    password: randomUUID(),
    returnSecureToken: true,
  });
  users.push(result);
  return result;
}

try {
  const owner = await newAccount();
  const visitor = await newAccount();
  const fields = Object.fromEntries(Object.entries({
    ownerId: owner.localId, title: "Prueba temporal de PawHelp",
    description: "Caso técnico de prueba para comprobar Firestore. No requiere ayuda.",
    city: "La Paz", category: "Alimento", photoUrl: process.env.PAWHELP_SMOKE_PHOTO_URL ?? "", status: "open",
  }).map(([key, value]) => [key, { stringValue: value }]));
  fields.location = { geoPointValue: { latitude: -16.5, longitude: -68.15 } };
  await request(`${root}:commit`, "POST", { writes: [{
    update: { name: `projects/${project}/databases/(default)/documents/cases/${caseId}`, fields },
    updateTransforms: ["createdAt", "updatedAt"].map((fieldPath) => ({ fieldPath, setToServerValue: "REQUEST_TIME" })),
  }] }, owner.idToken);
  saved = true;
  const observed = await request(caseUrl, "GET", null, visitor.idToken);
  assert.equal(observed.fields.title.stringValue, fields.title.stringValue);
  assert.equal(observed.fields.photoUrl.stringValue, fields.photoUrl.stringValue);
  assert.equal(Object.hasOwn(observed.fields, "photoId"), false);
  await request(caseUrl, "DELETE", null, visitor.idToken, 403);
  console.log("PASS Firestore: una cuenta publica, otra consulta y el borrado ajeno se rechaza.");
} finally {
  const cleanup = [];
  if (saved) {
    try { await request(caseUrl, "DELETE", null, users[0].idToken); }
    catch (error) { cleanup.push(error); }
  }
  for (const user of users) {
    try { await request(`${auth}:delete?key=${key}`, "POST", { idToken: user.idToken }); }
    catch (error) { cleanup.push(error); }
  }
  if (cleanup.length) throw new AggregateError(cleanup, `No se pudo limpiar toda la prueba ${caseId}.`);
  if (users.length) console.log("Datos y cuentas temporales eliminados.");
}
