const { createHash } = require('node:crypto');
const { PlanError, validId } = require('./project_workspace');

// Fail atomically rather than leaving dangling references for large projects.
const MAX_WRITES = 400;
const EVENTS = ['created', 'accepted', 'declined'];
const inboxId = (requestId, event) => createHash('sha256')
  .update(JSON.stringify([requestId, event])).digest('hex');

async function deleteOwnedProject(db, projectId, uid) {
  if (!validId(projectId) || !validId(uid)) throw new PlanError('Invalid project ID.', 400);
  return db.runTransaction(async tx => {
    const project = db.collection('projects').doc(projectId);
    const snapshot = await tx.get(project);
    if (!snapshot.exists) throw new PlanError('Project not found. Refresh My Projects.', 404);
    if (snapshot.data().ownerId !== uid) throw new PlanError('Only the project owner can delete it.', 403);
    const refs = new Map();
    function add(ref) {
      refs.set(ref.path, ref);
      if (refs.size > MAX_WRITES) throw new PlanError('Project has too many related records for safe atomic deletion. Contact support.', 409);
    }
    add(project);
    const workspace = db.collection('projectWorkspaces').doc(projectId);
    // Chat send transactions update this document; reading it before querying
    // messages prevents concurrent sends from escaping the deletion transaction.
    await tx.get(workspace);
    add(workspace);
    // Firestore does not cascade deletes to subcollections.
    let attachmentBytes = 0;
    for (const collection of ['messages', 'chatAttachments']) {
      const children = await tx.get(workspace.collection(collection).limit(MAX_WRITES + 1));
      for (const child of children.docs) {
        add(child.ref);
        if (collection === 'chatAttachments') {
          attachmentBytes += Buffer.byteLength(String(child.data().base64 || ''), 'utf8');
          // Leave space for other documents and index mutations under the
          // Firestore transaction-size limit. Never silently truncate cleanup.
          if (attachmentBytes > 4 * 1024 * 1024) throw new PlanError('Project has too many chat attachments for safe atomic deletion. Contact support.', 409);
        }
      }
    }
    const requests = await tx.get(db.collection('requests').where('projectId', '==', projectId).limit(MAX_WRITES + 1));
    for (const request of requests.docs) {
      add(request.ref);
      const data = request.data();
      // Known notification event IDs; delete even when the event does not exist.
      for (const event of EVENTS) {
        add(request.ref.collection('notificationEvents').doc(event));
        const recipient = event === 'created' ? data.receiverId : data.senderId;
        if (validId(recipient)) add(db.collection('users').doc(recipient).collection('notifications').doc(inboxId(request.id, event)));
      }
    }
    for (const [group, sourceField] of [['savedProjects', 'source'], ['recommendationFeedback', 'projectSource']]) {
      const related = await tx.get(db.collectionGroup(group).where('projectId', '==', projectId).limit(MAX_WRITES + 1));
      if (related.size > MAX_WRITES) throw new PlanError('Too many related records for safe atomic deletion. Contact support.', 409);
      for (const doc of related.docs) {
        // Do not delete an independent GitHub entry with the same ID.
        if (doc.data()[sourceField] === 'devsync' && /^users\/[^/]+\/(savedProjects|recommendationFeedback)\/[^/]+$/.test(doc.ref.path)) add(doc.ref);
      }
    }
    for (const ref of refs.values()) tx.delete(ref);
    return {ok: true, projectId};
  });
}
module.exports = { deleteOwnedProject, MAX_WRITES };
