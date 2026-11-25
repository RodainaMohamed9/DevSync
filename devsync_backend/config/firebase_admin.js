const {
  initializeApp,
  getApps,
  getApp,
  cert,
} = require("firebase-admin/app");

const {
  getFirestore,
  FieldValue,
} = require("firebase-admin/firestore");

const { getAuth } = require("firebase-admin/auth");
const { getMessaging } = require("firebase-admin/messaging");

const fs = require("node:fs");
const path = require("node:path");

const EXPECTED_PROJECT_ID = "devsync-t5";

// ========================================
// LOAD FIREBASE CREDENTIALS
// ========================================

function loadServiceAccount() {
  const environmentCredentials =
    process.env.FIREBASE_SERVICE_ACCOUNT_JSON;

  // Cloud deployment
  if (environmentCredentials?.trim()) {
    try {
      return JSON.parse(environmentCredentials);
    } catch {
      throw new Error(
        "Invalid FIREBASE_SERVICE_ACCOUNT_JSON configuration."
      );
    }
  }

  // Local development
  const credentialsPath = path.resolve(
    __dirname,
    "../service-account.json"
  );

  if (!fs.existsSync(credentialsPath)) {
    throw new Error(
      "Firebase credentials are missing. Configure the environment variable or local service account file."
    );
  }

  try {
    return JSON.parse(
      fs.readFileSync(credentialsPath, "utf8")
    );
  } catch {
    throw new Error(
      "Invalid local Firebase service account file."
    );
  }
}

// ========================================
// VALIDATE CREDENTIALS
// ========================================

const serviceAccount = loadServiceAccount();

if (
  serviceAccount.project_id !== EXPECTED_PROJECT_ID
) {
  throw new Error("Incorrect Firebase project.");
}

if (
  typeof serviceAccount.client_email !== "string" ||
  !serviceAccount.client_email.trim() ||
  typeof serviceAccount.private_key !== "string" ||
  !serviceAccount.private_key.trim()
) {
  throw new Error(
    "Incomplete Firebase service account credentials."
  );
}

// ========================================
// INITIALIZE FIREBASE ADMIN
// ========================================

const app =
  getApps().length > 0
    ? getApp()
    : initializeApp({
        credential: cert(serviceAccount),
        projectId: EXPECTED_PROJECT_ID,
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