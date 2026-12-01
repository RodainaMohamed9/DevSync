class WorkspaceError extends Error {
  constructor(message, status = 400) { super(message); this.status = status; }
}
function responsibilityPatch(request, uid, body) {
  if (!request) throw new WorkspaceError("Request not found.", 404);
  const side = request.senderId === uid ? "contributor" : request.receiverId === uid ? "owner" : null;
  if (!side) throw new WorkspaceError("You cannot access this collaboration.", 403);
  if (request.status !== "accepted") throw new WorkspaceError("Accept the collaboration first.", 409);
  const { role, responsibilities } = body || {};
  if (typeof role !== "string" || typeof responsibilities !== "string" || role.trim().length > 100 || responsibilities.trim().length > 1500 || !role.trim() || !responsibilities.trim()) throw new WorkspaceError("Enter a role and responsibilities (100 / 1500 characters maximum).");
  return { [`workspace.${side}`]: { role: role.trim(), responsibilities: responsibilities.trim() } };
}
module.exports = { WorkspaceError, responsibilityPatch };
