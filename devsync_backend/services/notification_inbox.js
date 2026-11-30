const crypto = require("node:crypto");

function buildInboxEvent({requestId, event, request, createdAt}) {
  const created = event === "created";
  if (!["created", "accepted", "declined"].includes(event)) {
    throw new Error("Unsupported inbox event");
  }
  const recipientId = created ? request.receiverId : request.senderId;
  if (typeof recipientId !== "string" || !recipientId || recipientId.includes("/") || recipientId === "." || recipientId === "..") {
    throw new Error("Invalid inbox recipient");
  }
  const id = crypto.createHash("sha256")
    .update(JSON.stringify([requestId, event])).digest("hex");
  return {
    id, recipientId,
    data: {
      requestId,
      event,
      projectTitle: typeof request.projectTitle === "string" ? request.projectTitle.slice(0, 100) : "Project",
      senderName: typeof request.senderName === "string" ? request.senderName.slice(0, 100) : "Developer",
      createdAt,
      read: false,
    },
  };
}

function createInboxEvent(transaction, db, input) {
  const item = buildInboxEvent(input);
  const ref = db.collection("users").doc(item.recipientId)
    .collection("notifications").doc(item.id);
  transaction.create(ref, item.data);
}

module.exports = { buildInboxEvent, createInboxEvent };
