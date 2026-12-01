const { randomUUID } = require('node:crypto');
class PlanError extends Error {
  constructor(message, status = 400) { super(message); this.status = status; }
}
const fail = (message, status) => { throw new PlanError(message, status); };
const validId = v => typeof v === 'string' && v.length > 0 && v.length <= 200 && !/[\/\u0000-\u001f\u007f]/.test(v) && v !== '.' && v !== '..';
function label(v, max, required = true) {
  if (typeof v !== 'string' || v.trim().length > max || (required && !v.trim())) fail('Invalid task or project text.');
  return v.trim();
}
function labels(v, maxCount, maxLength) {
  if (!Array.isArray(v) || v.length > maxCount) fail('Invalid list.');
  return [...new Set(v.map(x => label(x, maxLength)))];
}
function membersFor(project, requests) {
  const members = new Map([[project.ownerId, {uid: project.ownerId, name: String(project.ownerName || 'Project owner').slice(0,150), owner: true}]]);
  for (const r of requests) {
    if (r.status === 'accepted' && r.receiverId === project.ownerId && validId(r.senderId) && !members.has(r.senderId)) {
      members.set(r.senderId, {uid: r.senderId, name: String(r.senderName || 'Contributor').slice(0,150), owner: false});
    }
  }
  return [...members.values()];
}
function assertMember(members, uid) { if (!members.some(m => m.uid === uid)) fail('Only the owner and accepted collaborators can access this workspace.', 403); }
function assertOwner(project, uid) { if (project.ownerId !== uid) fail('Only the project owner can change the plan.', 403); }
function validateTasks(raw, members, previous = []) {
  if (!Array.isArray(raw) || raw.length > 40) fail('A plan supports up to 40 tasks.');
  const known = new Set(), prior = new Map(previous.map(t => [t.id,t]));
  const tasks = raw.map(t => {
    if (!t || typeof t !== 'object' || !validId(t.id) || known.has(t.id)) fail('Task IDs must be unique.');
    if (!Array.isArray(t.dependencies) || t.dependencies.length > 10 || new Set(t.dependencies).size !== t.dependencies.length || !t.dependencies.every(d => known.has(d))) fail('Dependencies must refer to earlier tasks; cycles are not allowed.');
    known.add(t.id);
    const assigneeId = t.assigneeId ?? null;
    if (assigneeId !== null && !members.some(m => m.uid === assigneeId)) fail('Assign tasks only to the owner or accepted collaborators.');
    const next = {id:t.id,title:label(t.title,100),role:label(t.role,80),description:label(t.description ?? '',1000,false),acceptance:label(t.acceptance,500),skills:labels(t.skills ?? [],12,50),dependencies:[...t.dependencies],assigneeId};
    const old = prior.get(t.id);
    if (old && old.status !== 'todo') {
      for (const key of Object.keys(next)) if (JSON.stringify(next[key]) !== JSON.stringify(old[key])) fail('Started tasks cannot be edited. Complete or request changes first.',409);
      return old;
    }
    return {...next,status:'todo',evidence:'',reviewNote:''};
  });
  if (previous.some(t => t.status !== 'todo' && !known.has(t.id))) fail('Started tasks cannot be removed.',409);
  return tasks;
}
function verifyRevision(plan, revision) { if (!plan || plan.revision !== revision) fail('The workspace changed. Refresh and try again.',409); }
function updateTask(tasks, {uid,ownerId,taskId,action,evidence='',note=''}) {
  const task = tasks.find(t => t.id === taskId);
  if (!task) fail('Task not found.',404);
  const owner = uid === ownerId, assigned = uid === task.assigneeId;
  const available = task.dependencies.every(id => tasks.find(t => t.id === id)?.status === 'done');
  let updated;
  if (action === 'start' && assigned && task.status === 'todo' && available) updated={...task,status:'in_progress'};
  else if (action === 'submit' && assigned && task.status === 'in_progress' && available) {
    const url=label(evidence,500,false);
    if (url && !/^https:\/\/github\.com\/[a-zA-Z0-9_.-]+\/[a-zA-Z0-9_.-]+\/(pull\/[0-9]+|commit\/[a-fA-F0-9]{7,64})$/.test(url)) fail('Use a GitHub pull request or commit URL.');
    updated={...task,status:'submitted',evidence:url,reviewNote:''};
  } else if (action === 'approve' && owner && task.status === 'submitted' && available) updated={...task,status:'done',reviewNote:label(note,500,false)};
  else if (action === 'changes' && owner && task.status === 'submitted') updated={...task,status:'in_progress',reviewNote:label(note,500)};
  else fail('This task action is not allowed or prerequisites are incomplete.',409);
  return tasks.map(t=>t.id===taskId?updated:t);
}
function activity(plan,uid,action,taskId=null) { return [...(plan.activity || []),{uid,action,taskId,at:new Date().toISOString()}].slice(-30); }
function projectInput(raw) {
  if (!raw || typeof raw !== 'object') fail('Invalid project.');
  const title=label(raw.title,100), description=label(raw.description,2000), requiredSkills=labels(raw.requiredSkills,20,50);
  if (!requiredSkills.length) fail('Add required skills.');
  const {difficulty,contributionType}=raw;
  if (!['Beginner','Intermediate','Advanced'].includes(difficulty) || !['General','Feature','Bug Fix','Documentation','Testing','UI/UX','Refactoring'].includes(contributionType)) fail('Invalid project type.');
  const repositoryUrl=label(raw.repositoryUrl ?? '',500,false);
  if (repositoryUrl && (!/^https:\/\/github\.com\/[a-zA-Z0-9_.-]+\/[a-zA-Z0-9_.-]+$/.test(repositoryUrl) || repositoryUrl.split('/').slice(-2).some(x=>x==='.'||x==='..'))) fail('Invalid repository URL.');
  return {title,description,requiredSkills,difficulty,contributionType,repositoryUrl};
}
function planContext(project){return {title:project.title,description:project.description||"",requiredSkills:project.requiredSkills||[],difficulty:project.difficulty||"Beginner",contributionType:project.contributionType||"General",repositoryUrl:project.repositoryUrl||""};}
function newPlan(project,members,tasks=[],uid=project.ownerId) {return {project:planContext(project),ownerId:project.ownerId,projectTitle:project.title,memberIds:members.map(m=>m.uid),members,tasks,revision:randomUUID(),activity:[{uid,action:'created',taskId:null,at:new Date().toISOString()}]};}
module.exports={PlanError,validId,validateTasks,membersFor,assertMember,assertOwner,verifyRevision,updateTask,activity,projectInput,newPlan,planContext};
