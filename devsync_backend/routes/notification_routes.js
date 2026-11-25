const express = require("express");

const {
  db,
  FieldValue,
} = require("../config/firebase_admin");

const {
  requireAuth,
} = require("../middleware/auth_middleware");

const {
  sendNotification,
} = require("../services/notification_service");

const { createRateLimiter } = require("../middleware/rate_limit");
const router = express.Router();
const rateLimit = createRateLimiter({ maxRequests: 10 });

router.post("/request-event", requireAuth, rateLimit, async (req, res) => {
  const { requestId, event } = req.body || {};

  const allowedEvents = [
    "created",
    "accepted",
    "declined",
  ];

  if (
    typeof requestId !== "string" ||
    !requestId.trim() ||
    requestId.includes("/") ||
    requestId.length > 1500 ||
    !allowedEvents.includes(event)
  ) {
    return res.status(400).json({
      error: "Invalid notification event.",
    });
  }

  const requestRef = db
    .collection("requests")
    .doc(requestId);

  const eventRef = requestRef
    .collection("notificationEvents")
    .doc(event);

  let claimed = false;

  try {
    const result = await db.runTransaction(async (transaction) => {
      const snapshot = await transaction.get(requestRef);
      const eventSnapshot = await transaction.get(eventRef);

      if (!snapshot.exists) {
        return { error: "Request not found.", status: 404 };
      }

      const request = snapshot.data();
      let recipientId;
      let title;
      let body;

      if (event === "created") {
        if (request.senderId !== req.user.uid) {
          return { error: "Forbidden.", status: 403 };
        }

        if (request.status !== "pending") {
          return { error: "Request is not pending.", status: 409 };
        }

        recipientId = request.receiverId;
        title = "New collaboration request";
        body = "You have received a new collaboration request.";
      } else {
        if (request.receiverId !== req.user.uid) {
          return { error: "Forbidden.", status: 403 };
        }

        if (request.status !== event) {
          return { error: "Request status mismatch.", status: 409 };
        }

        recipientId = request.senderId;

        if (event === "accepted") {
          title = "Request accepted";
          body = "Your collaboration request has been accepted.";
        } else {
          title = "Request declined";
          body = "Your collaboration request has been declined.";
        }
      }

      if (
        typeof recipientId !== "string" ||
        !recipientId ||
        recipientId.includes("/") ||
        recipientId === req.user.uid
      ) {
        return { error: "Invalid recipient.", status: 400 };
      }

      if (eventSnapshot.exists) {
        return { duplicate: true };
      }

      transaction.create(eventRef, {
        status: "processing",
        createdAt: FieldValue.serverTimestamp(),
      });

      return {
        recipientId,
        title,
        body,
      };
    });

    if (result.error) {
      return res.status(result.status).json({
        error: result.error,
      });
    }

    if (result.duplicate) {
      return res.json({
        success: true,
        duplicate: true,
      });
    }

    claimed = true;

    const delivery = await sendNotification({
      userId: result.recipientId,
      title: result.title,
      body: result.body,
      data: {
        type: "collaboration_request",
        requestId,
        event,
        screen: "requests",
      },
    });

    await eventRef.update({
      status: "completed",
      delivery,
      completedAt: FieldValue.serverTimestamp(),
    });

    return res.json({
      success: true,
      delivery,
    });
  } catch (error) {
    console.error("Notification error:", error.code || "unknown");

    if (claimed) {
      await eventRef.update({
        status: "failed",
        failedAt: FieldValue.serverTimestamp(),
      }).catch(() => {});
    }

    return res.status(500).json({
      error: "Unable to process notification.",
    });
  }
});

module.exports = router;
