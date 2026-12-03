const express = require("express");
const crypto = require("node:crypto");

const {
  db,
  FieldValue,
} = require("../config/firebase_admin");

const { requireAuth } = require("../middleware/auth_middleware");

const { createRateLimiter } = require("../middleware/rate_limit");
const { createInboxEvent } = require("../services/notification_inbox");
const { syncAcceptedWorkspace } = require("../services/workspace_membership");
const { PlanError } = require("../services/project_workspace");
const router = express.Router();
const rateLimit = createRateLimiter({ maxRequests: 10 });

class RequestError extends Error {
  constructor(message, status = 400) {
    super(message);
    this.status = status;
  }
}

function validId(value) {
  return (
    typeof value === "string" &&
    value.trim().length > 0 &&
    value.length <= 200 &&
    !value.includes("/") &&
    value !== "." &&
    value !== ".."
  );
}

function createRequestId(senderId, projectId) {
  return crypto
    .createHash("sha256")
    .update(JSON.stringify([senderId, projectId]))
    .digest("hex");
}

// Create collaboration request
router.post("/", requireAuth, rateLimit, async (req, res) => {
  try {
    const senderId = req.user.uid;
    const projectId = req.body?.projectId;

    if (!validId(projectId)) {
      throw new RequestError("Invalid project ID.");
    }

    const requestId = createRequestId(
      senderId,
      projectId
    );

    const projectRef = db
      .collection("projects")
      .doc(projectId);

    const senderRef = db
      .collection("users")
      .doc(senderId);

    const requestRef = db
      .collection("requests")
      .doc(requestId);

    await db.runTransaction(async (transaction) => {
      const projectSnapshot =
        await transaction.get(projectRef);

      const senderSnapshot =
        await transaction.get(senderRef);

      const requestSnapshot =
        await transaction.get(requestRef);

      if (!projectSnapshot.exists) {
        throw new RequestError(
          "Project not found.",
          404
        );
      }

      if (!senderSnapshot.exists) {
        throw new RequestError(
          "Complete your profile first.",
          403
        );
      }

      const project = projectSnapshot.data();
      const sender = senderSnapshot.data();

      if (project.status !== "open") {
        throw new RequestError(
          "This project is no longer open.",
          409
        );
      }

      if (!validId(project.ownerId)) {
        throw new RequestError(
          "Invalid project owner.",
          409
        );
      }

      if (project.ownerId === senderId) {
        throw new RequestError(
          "You cannot request your own project."
        );
      }

      if (requestSnapshot.exists) {
        throw new RequestError(
          "A request already exists for this project.",
          409
        );
      }

      // Check requests created by older app versions.
      const existingQuery = db
        .collection("requests")
        .where("senderId", "==", senderId)
        .where("projectId", "==", projectId)
        .limit(1);

      const existingRequests =
        await transaction.get(existingQuery);

      if (!existingRequests.empty) {
        throw new RequestError(
          "A request already exists for this project.",
          409
        );
      }

      const ownerSnapshot = await transaction.get(
        db.collection("users").doc(project.ownerId)
      );

      if (!ownerSnapshot.exists) {
        throw new RequestError(
          "Project owner is unavailable.",
          409
        );
      }

      const requestData = {
        senderId,
        senderName:
          sender.displayName ||
          req.user.name ||
          "Developer",
        receiverId: project.ownerId,
        projectId,
        projectTitle: project.title,
        status: "pending",
        createdAt: FieldValue.serverTimestamp(),
      };
      transaction.create(requestRef, requestData);
      createInboxEvent(transaction, db, {
        requestId, event: "created", request: requestData,
        createdAt: FieldValue.serverTimestamp(),
      });
    });

    return res.status(201).json({
      success: true,
      requestId,
      status: "pending",
    });
  } catch (error) {
    if (error instanceof RequestError || error instanceof PlanError) {
      return res.status(error.status).json({
        message: error.message,
      });
    }

    console.error(
      "Create collaboration request failed:",
      error.code || error.message
    );

    return res.status(500).json({
      message: "Unable to create request.",
    });
  }
});

// Accept or decline collaboration request
router.post("/:requestId/status", requireAuth, rateLimit, async (req, res) => {
  try {
    const uid = req.user.uid;
    const requestId = req.params.requestId;
    const status = req.body?.status;

    if (!validId(requestId)) {
      throw new RequestError("Invalid request ID.");
    }

    if (!["accepted", "declined"].includes(status)) {
      throw new RequestError("Invalid request status.");
    }

    const requestRef = db
      .collection("requests")
      .doc(requestId);

    await db.runTransaction(async (transaction) => {
      const snapshot =
        await transaction.get(requestRef);

      if (!snapshot.exists) {
        throw new RequestError(
          "Request not found.",
          404
        );
      }

      const request = snapshot.data();

      if (request.receiverId !== uid) {
        throw new RequestError(
          "You cannot modify this request.",
          403
        );
      }

      if (request.status !== "pending") {
        throw new RequestError(
          "This request has already been reviewed.",
          409
        );
      }

      const projectSnapshot = await transaction.get(
        db.collection("projects").doc(request.projectId)
      );

      if (
        !projectSnapshot.exists ||
        projectSnapshot.data().ownerId !== uid
      ) {
        throw new RequestError(
          "Project ownership could not be verified.",
          403
        );
      }

      if (
        status === "accepted" &&
        projectSnapshot.data().status !== "open"
      ) {
        throw new RequestError(
          "This project is closed.",
          409
        );
      }

      // Grant workspace membership in the same transaction as acceptance.
      // This makes chat listeners available without requiring a manual workspace refresh.
      if (status === "accepted") {
        await syncAcceptedWorkspace(transaction, db, request.projectId,
          projectSnapshot.data(), requestId, () => FieldValue.serverTimestamp());
      }

      transaction.update(requestRef, {
        status,
        updatedAt: FieldValue.serverTimestamp(),
      });
      createInboxEvent(transaction, db, {
        requestId, event: status, request,
        createdAt: FieldValue.serverTimestamp(),
      });
    });

    return res.json({
      success: true,
      requestId,
      status,
    });
  } catch (error) {
    if (error instanceof RequestError || error instanceof PlanError) {
      return res.status(error.status).json({
        message: error.message,
      });
    }

    console.error(
      "Update collaboration request failed:",
      error.code || error.message
    );

    return res.status(500).json({
      message: "Unable to update request.",
    });
  }
});

// Each participant edits only their own responsibilities. Client writes remain denied.
const { WorkspaceError, responsibilityPatch } = require("../services/collaboration_workspace");
router.post("/:requestId/workspace", requireAuth, rateLimit, async (req, res) => {
  const requestId = req.params.requestId;
  if (!validId(requestId)) return res.status(400).json({error: "Invalid request ID."});
  try {
    const ref = db.collection("requests").doc(requestId);
    await db.runTransaction(async tx => {
      const snapshot = await tx.get(ref);
      const patch = responsibilityPatch(snapshot.exists ? snapshot.data() : null, req.user.uid, req.body);
      tx.update(ref, {...patch, updatedAt: FieldValue.serverTimestamp()});
    });
    return res.json({success: true});
  } catch (error) {
    if (error instanceof WorkspaceError) return res.status(error.status).json({error: error.message});
    console.error("Workspace update failed:", error.code || "unknown");
    return res.status(503).json({error: "Unable to save responsibilities."});
  }
});
module.exports = router;
