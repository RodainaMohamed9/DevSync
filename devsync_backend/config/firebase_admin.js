const {
  initializeApp,
  getApps,
  getApp,
  cert,
} = require("firebase-admin/app");

const { getFirestore, FieldValue } = require("firebase-admin/firestore");
const { getAuth } = require("firebase-admin/auth");
const { getMessaging } = require("firebase-admin/messaging");

const fs = require("node:fs");
const path = require("node:path");

const credentialsPath = path.resolve(
  __dirname,
  "../service-account.json"
);

if (!fs.existsSync(credentialsPath)) {
  throw new Error("Firebase service account file is missing.");
}

const serviceAccount = JSON.parse(
  fs.readFileSync(credentialsPath, "utf8")
);

if (serviceAccount.project_id !== "devsync-t5") {
  throw new Error("Incorrect Firebase project.");
}

const app = getApps().length > 0
  ? getApp()
  : initializeApp({
      credential: cert(serviceAccount),
      projectId: serviceAccount.project_id,
    });

const db = getFirestore(app);
const auth = getAuth(app);
const messaging = getMessaging(app);

module.exports = {
  app,
  db,
  auth,
  messaging,
  FieldValue,
};