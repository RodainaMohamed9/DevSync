const {
  db,
  messaging,
} = require("../config/firebase_admin");

async function sendNotification({
  userId,
  title,
  body,
  data = {},
}) {
  const userRef = db.collection("users").doc(userId);
  const userSnapshot = await userRef.get();

  if (!userSnapshot.exists) {
    return { sent: 0, reason: "user_not_found" };
  }

  const user = userSnapshot.data();

  if (user.notificationPreferences?.pushEnabled === false) {
    return { sent: 0, reason: "notifications_disabled" };
  }

  const devicesSnapshot = await userRef
    .collection("devices")
    .get();

  const devices = devicesSnapshot.docs
    .map((doc) => ({
      ref: doc.ref,
      token: doc.data().token,
    }))
    .filter(
      (device) =>
        typeof device.token === "string" &&
        device.token.length > 0
    );

  if (devices.length === 0) {
    return { sent: 0, reason: "no_registered_devices" };
  }

  const tokens = [...new Set(devices.map((device) => device.token))];

  let successCount = 0;
  let failureCount = 0;

  for (let offset = 0; offset < tokens.length; offset += 500) {
    const batch = tokens.slice(offset, offset + 500);

    const response = await messaging.sendEachForMulticast({
      tokens: batch,

      notification: {
        title,
        body,
      },

      data: {
        ...data,
        recipientId: userId,
      },

      android: {
        priority: "high",
        notification: {
          channelId: "high_importance_channel",
          sound: "default",
        },
      },

      apns: {
        payload: {
          aps: {
            sound: "default",
          },
        },
      },

      webpush: {
        notification: {
          icon: "/icons/Icon-192.png",
        },
      },
    });

    successCount += response.successCount;
    failureCount += response.failureCount;

    const invalidTokens = new Set();

    response.responses.forEach((result, index) => {
      if (result.success) return;

      const code = result.error?.code;

      if (
        code === "messaging/registration-token-not-registered" ||
        code === "messaging/invalid-registration-token"
      ) {
        invalidTokens.add(batch[index]);
      }
    });

    await Promise.all(
      devices
        .filter((device) => invalidTokens.has(device.token))
        .map((device) =>
          db.runTransaction(async (transaction) => {
            const current = await transaction.get(device.ref);

            if (
              current.exists &&
              current.data().token === device.token
            ) {
              transaction.delete(device.ref);
            }
          })
        )
    );
  }

  return {
    sent: successCount,
    failed: failureCount,
  };
}

module.exports = { sendNotification };