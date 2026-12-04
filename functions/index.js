const { createHash, randomUUID } = require("node:crypto");
const { initializeApp } = require("firebase-admin/app");
const { getAuth } = require("firebase-admin/auth");
const { getFirestore, Timestamp } = require("firebase-admin/firestore");
const { defineSecret } = require("firebase-functions/params");
const { onRequest } = require("firebase-functions/v2/https");

initializeApp();

const cloudinaryKey = defineSecret("CLOUDINARY_API_KEY");
const cloudinarySecret = defineSecret("CLOUDINARY_API_SECRET");

exports.signCasePhoto = onRequest(
  { cors: true, secrets: [cloudinaryKey, cloudinarySecret] },
  async (request, response) => {
    if (request.method !== "POST") {
      response.sendStatus(405);
      return;
    }
    const token = request.get("Authorization")?.match(/^Bearer (.+)$/)?.[1];
    let user;
    try {
      if (!token) {
        response.sendStatus(401);
        return;
      }
      user = await getAuth().verifyIdToken(token, true);
    } catch {
      response.sendStatus(401);
      return;
    }
    try {
      const db = getFirestore();
      const limit = db.collection("photoUploadLimits").doc(user.uid);
      const timestamp = Math.floor(Date.now() / 1000);
      const allowed = await db.runTransaction(async (transaction) => {
        const last = (await transaction.get(limit)).get("at");
        if (last && timestamp - last.seconds < 15) return false;
        transaction.set(limit, { at: Timestamp.fromMillis(timestamp * 1000) });
        return true;
      });
      if (!allowed) {
        response.sendStatus(429);
        return;
      }
      const publicId = `pawhelp/${user.uid}/${randomUUID()}`;
      const preset = "pawhelp";
      const payload = `public_id=${publicId}&timestamp=${timestamp}&upload_preset=${preset}`;
      const signature = createHash("sha256").update(payload + cloudinarySecret.value()).digest("hex");
      response.set("Cache-Control", "no-store").json({
        api_key: cloudinaryKey.value(), timestamp, signature,
        public_id: publicId, upload_preset: preset,
      });
    } catch (error) {
      console.error("Cloudinary authorization failed", error.code);
      response.sendStatus(500);
    }
  },
);
