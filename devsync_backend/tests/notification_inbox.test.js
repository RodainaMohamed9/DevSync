const { test } = require("node:test");
const assert = require("node:assert/strict");
const { buildInboxEvent, createInboxEvent } = require("../services/notification_inbox");
const request = { senderId: "sender", receiverId: "owner", senderName: "Developer", projectTitle: "App" };
const event = (name) => buildInboxEvent({ requestId: "req-1", event: name, request, createdAt: "timestamp" });
test("incoming notification belongs to project owner", () => {
  const item = event("created");
  assert.equal(item.recipientId, "owner");
  assert.equal(item.data.read, false);
  assert.equal(item.data.requestId, "req-1");
});
test("status notifications belong to original sender", () => {
  for (const status of ["accepted", "declined"]) assert.equal(event(status).recipientId, "sender");
});
test("event ids are deterministic and separate", () => {
  assert.equal(event("created").id, event("created").id);
  assert.notEqual(event("accepted").id, event("declined").id);
});
test("invalid events and recipients are rejected", () => {
  assert.throws(() => event("unknown"));
  assert.throws(() => buildInboxEvent({ requestId: "req", event: "created", request: { receiverId: "a/b" } }));
});
test("inbox creation uses transaction and recipient-scoped path", () => {
  const ref = (path) => ({ path, collection: (name) => ref(`${path}/${name}`), doc: (name) => ref(`${path}/${name}`) });
  const writes = [];
  createInboxEvent({ create: (document, data) => writes.push({ document, data }) }, ref("db"), {requestId: "req-1", event: "created", request, createdAt: "timestamp"});
  assert.equal(writes.length, 1);
  assert.equal(writes[0].document.path, `db/users/owner/notifications/${event("created").id}`);
});
