import assert from "node:assert/strict";
import { randomUUID } from "node:crypto";

const project = "demo-pawhelp";
const authHost = process.env.FIREBASE_AUTH_EMULATOR_HOST;
const dbHost = process.env.FIRESTORE_EMULATOR_HOST;
if (!authHost || !dbHost) throw new Error("Run this test with the Firebase emulators.");
const databaseName = `projects/${project}/databases/(default)/documents`;
const root = `http://${dbHost}/v1/${databaseName}`;

async function request(url, token, method = "GET", body, status = 200) {
  const response = await fetch(url, {
    method,
    headers: {
      ...(token && { Authorization: `Bearer ${token}` }),
      ...(body && { "Content-Type": "application/json" }),
    },
    body: body && JSON.stringify(body),
  });
  const data = await response.json();
  assert.equal(response.status, status, JSON.stringify(data));
  return data;
}

async function account() {
  const data = await request(
    `http://${authHost}/identitytoolkit.googleapis.com/v1/accounts:signUp?key=demo`,
    null, "POST", {
      email: `pawhelp-${randomUUID()}@example.com`,
      password: randomUUID(),
      returnSecureToken: true,
    },
  );
  return { uid: data.localId, token: data.idToken };
}

function value(input) {
  if (typeof input === "string") return { stringValue: input };
  if (Array.isArray(input)) return { arrayValue: { values: input.map(value) } };
  return { geoPointValue: input };
}

const stringFields = (data) => Object.fromEntries(
  Object.entries(data).map(([key, input]) => [key, value(input)]),
);

function write(path, data, timestamps, update = false) {
  return {
    update: { name: `${databaseName}/${path}`, fields: stringFields(data) },
    ...(update && { updateMask: { fieldPaths: Object.keys(data) }, currentDocument: { exists: true } }),
    updateTransforms: timestamps.map((fieldPath) => ({ fieldPath, setToServerValue: "REQUEST_TIME" })),
  };
}

function commit(user, writes, status = 200) {
  return request(`${root}:commit`, user.token, "POST", { writes }, status);
}

const [owner, helper, outsider] = await Promise.all([account(), account(), account()]);
const caseId = randomUUID();
const casePath = `cases/${caseId}`;
const item = {
  ownerId: owner.uid, title: "Caso de prueba", description: "Una mascota necesita alimento.",
  city: "La Paz", category: "Alimento", location: { latitude: -16.5, longitude: -68.15 },
  photoUrl: "", status: "open",
};

await commit(owner, [
  write(`profiles/${owner.uid}`, { name: "Persona de prueba", city: "La Paz" }, []),
  write(casePath, item, ["createdAt", "updatedAt"]),
]);
await request(`${root}/${casePath}`, helper.token);
await request(`${root}/profiles/${owner.uid}`, helper.token, "GET", undefined, 403);
await commit(helper, [write(casePath, { title: "Sin permiso" }, ["updatedAt"], true)], 403);
await commit(owner, [write(casePath, { title: "Caso de prueba editado" }, ["updatedAt"], true)]);
const photoUrl = "https://res.cloudinary.com/dlh6pnnd9/image/upload/v123/test.jpg";
await commit(owner, [write(casePath, { photoUrl }, ["updatedAt"], true)]);
const withPhoto = await request(`${root}/${casePath}`, helper.token);
assert.equal(withPhoto.fields.photoUrl.stringValue, photoUrl);
assert.equal(Object.hasOwn(withPhoto.fields, "photoId"), false);
await commit(owner, [write(casePath, { photoUrl: "https://example.com/test.png" }, ["updatedAt"], true)], 403);
console.log("PASS profile privacy, case creation, cross-account read, owner-only edit and photo URL validation");

const privateProfile = `profiles/${owner.uid}`;
await commit(owner, [write(privateProfile, { phone: "+59170000000" }, [], true)]);
const ownProfile = await request(`${root}/${privateProfile}`, owner.token);
assert.equal(ownProfile.fields.phone.stringValue, "+59170000000");
await request(`${root}/${privateProfile}`, helper.token, "GET", undefined, 403);
await commit(owner, [write(privateProfile, { phone: "invalid" }, [], true)], 403);
await commit(owner, [write(casePath, { contactPhone: "+59170000001" }, ["updatedAt"], true)]);
const publicCase = await request(`${root}/${casePath}`, null);
assert.equal(publicCase.fields.contactPhone.stringValue, "+59170000001");
assert.equal(Object.hasOwn(publicCase.fields, "phone"), false);
await commit(helper, [write(casePath, { contactPhone: "+59170000002" }, ["updatedAt"], true)], 403);
await commit(owner, [write(casePath, { contactPhone: "invalid" }, ["updatedAt"], true)], 403);
const clearContact = write(casePath, {}, ["updatedAt"], true);
clearContact.updateMask.fieldPaths = ["contactPhone"];
await commit(owner, [clearContact]);
const clearedCase = await request(`${root}/${casePath}`, null);
assert.equal(Object.hasOwn(clearedCase.fields, "contactPhone"), false);
console.log("PASS profile phone stays private; public case contact is optional and removable by its owner");

const offerId = `${caseId}_${helper.uid}`;
const offerPath = `offers/${offerId}`;
const event = (uid, id, kind) =>
  write(`inbox/${uid}/events/${id}`, { offerId, kind }, ["createdAt"]);
const offerEvent = (user, kind) => ({
  eventBy: user.uid, eventKind: kind, eventId: randomUUID().replaceAll("-", "").slice(0, 20),
});

const offered = offerEvent(helper, "offered");
await commit(helper, [
  write(offerPath, {
    ...offered, caseId, caseTitle: "Caso de prueba editado", ownerId: owner.uid,
    helperId: helper.uid, participants: [owner.uid, helper.uid], status: "offered",
  }, ["updatedAt"]),
  event(owner.uid, offered.eventId, "offered"),
]);
await request(`${root}/inbox/${owner.uid}/events/${offered.eventId}`, owner.token);
await request(`${root}/inbox/${owner.uid}/events/${offered.eventId}`, outsider.token, "GET", undefined, 403);
await request(`${root}/${offerPath}`, outsider.token, "GET", undefined, 403);
const accepted = offerEvent(owner, "accepted");
const statusWrite = write(offerPath, { ...accepted, status: "accepted" }, ["updatedAt"], true);
await commit(helper, [statusWrite, event(helper.uid, accepted.eventId, "accepted")], 403);
await commit(owner, [statusWrite, event(helper.uid, accepted.eventId, "accepted")]);
const message = offerEvent(helper, "message");
const messagePath = `${offerPath}/messages/${message.eventId}`;
await commit(helper, [
  write(offerPath, message, ["updatedAt"], true),
  write(messagePath, { senderId: helper.uid, text: "Puedo llevar alimento." }, ["createdAt"]),
  event(owner.uid, message.eventId, "message"),
]);
await request(`${root}/${messagePath}`, owner.token);
await request(`${root}/${messagePath}`, outsider.token, "GET", undefined, 403);
const reply = offerEvent(owner, "message");
await commit(owner, [
  write(offerPath, reply, ["updatedAt"], true),
  write(`${offerPath}/messages/${reply.eventId}`, { senderId: owner.uid, text: "Gracias, puedo recibirlo mañana." }, ["createdAt"]),
  event(helper.uid, reply.eventId, "message"),
]);
const replyEvent = `inbox/${helper.uid}/events/${reply.eventId}`;
const unreadReply = await request(`${root}/${replyEvent}`, helper.token);
assert.equal(unreadReply.fields.kind.stringValue, "message");
assert.equal(Object.hasOwn(unreadReply.fields, "readAt"), false);
const markRead = write(replyEvent, { kind: "message" }, ["readAt"], true);
await commit(owner, [markRead], 403);
await commit(helper, [markRead]);
const readReply = await request(`${root}/${replyEvent}`, helper.token);
assert.ok(readReply.fields.readAt.timestampValue);
await commit(helper, [write(replyEvent, { kind: "confirmed" }, [], true)], 403);
console.log("PASS owner reply notifies helper; only the recipient can mark a notification read");
const confirmed = offerEvent(owner, "confirmed");
await commit(owner, [
  write(offerPath, { ...confirmed, status: "confirmed" }, ["updatedAt"], true),
  event(helper.uid, confirmed.eventId, "confirmed"),
]);
console.log("PASS two-account offering, owner acceptance, private chat, inbox and confirmation");

const historyId = randomUUID();
const historyPath = `${casePath}/history/${historyId}`;
await commit(owner, [
  write(casePath, { status: "resolved", lastHistoryId: historyId }, ["updatedAt"], true),
  write(historyPath, { from: "open", to: "resolved" }, ["createdAt"]),
]);
await request(`${root}/${historyPath}`, owner.token);
await request(`${root}/${historyPath}`, helper.token, "GET", undefined, 403);
const report = write(`${casePath}/reports/${helper.uid}`, { reason: "Información que requiere revisión." }, ["createdAt"]);
await commit(helper, [report]);
await commit(helper, [report], 403);
await commit(helper, [{ delete: `${databaseName}/${casePath}` }], 403);
await commit(owner, [{ delete: `${databaseName}/${casePath}` }]);
await request(`${root}/${casePath}`, helper.token, "GET", undefined, 404);
console.log("PASS case history, report creation, prevention of duplicate reports and owner-only deletion");
