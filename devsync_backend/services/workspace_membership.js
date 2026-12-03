const W = require('./project_workspace');

// All reads happen before any writes. Caller has already checked project
// ownership, request state, and whether the project is open.
async function syncAcceptedWorkspace(tx, db, projectId, project, acceptedRequestId, timestamp) {
  const ref = db.collection('projectWorkspaces').doc(projectId);
  const requests = await tx.get(db.collection('requests').where('projectId', '==', projectId).limit(201));
  if (requests.size > 200) throw new W.PlanError('This workspace exceeds the supported collaboration limit.', 409);
  const current = await tx.get(ref);
  const entries = requests.docs.map(doc => doc.id === acceptedRequestId
    ? {...doc.data(), status: 'accepted'} : doc.data());
  const members = W.membersFor(project, entries);
  const updatedAt = timestamp();
  if (current.exists) {
    // Keep tasks, revision, chat fields and activity intact.
    tx.update(ref, {members, memberIds: members.map(m => m.uid),
      project: W.planContext(project), projectTitle: project.title, updatedAt});
  } else {
    tx.create(ref, {...W.newPlan(project, members, []), updatedAt});
  }
}
module.exports = { syncAcceptedWorkspace };
