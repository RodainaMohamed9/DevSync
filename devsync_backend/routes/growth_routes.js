const express = require("express");
const { requireAuth } = require("../middleware/auth_middleware");
const { createRateLimiter } = require("../middleware/rate_limit");
const { db } = require("../config/firebase_admin");
const { goals, generateGrowth, generationDiagnostic, generationMessage } = require("../services/growth_service");
const { validateLearning } = require("../services/learning_preferences");
const router = express.Router();
const limit = createRateLimiter({ maxRequests: 2 });
router.post("/", requireAuth, limit, async (req, res) => {
  const goal = req.body?.goal;
  const version = req.body?.schemaVersion ?? 1;
  if (![1, 2].includes(version)) return res.status(400).json({error: "Unsupported roadmap version."});
  if (!goals.includes(goal)) return res.status(400).json({error: "Select a valid learning goal."});
  let learning;
  if (req.body?.learning !== undefined) {
    try {
      if (version !== 2) throw new Error('Learning choices require graph schema 2');
      learning = validateLearning(req.body.learning);
      if (learning.mode === 'concept' && goal !== 'Explore my potential') throw new Error('Invalid concept goal');
    } catch (_) {
      return res.status(400).json({error: 'Invalid learning choices. Select a valid topic and objective.'});
    }
  }
  try {
    const snapshot = await db.collection("users").doc(req.user.uid).get();
    if (!snapshot.exists) return res.status(404).json({error: "Developer profile not found."});
    const user = snapshot.data();
    const skills = Array.isArray(user.skills) ? user.skills.filter(s => typeof s === "string" && s.trim()).slice(0, 30).map(s => s.trim().slice(0, 80)) : [];
    if (!skills.length) return res.status(400).json({error: "Add skills to your profile first."});
    const level = ["Beginner", "Intermediate", "Advanced"].includes(user.level) ? user.level : "Unknown";
    const focusSkills = Array.isArray(req.body?.focusSkills) ? req.body.focusSkills.filter(s => typeof s === "string" && s.trim()).slice(0, 20).map(s => s.trim().slice(0, 80)) : [];
    const graph = await generateGrowth({skills, level, focusSkills, ...(learning ? {learning} : {})}, goal, version);
    const plan = learning ? validateGraph({...graph, learning}) : graph;
    return res.json({source: "gemini", goal, ...plan});
  } catch (error) {
    console.error("Growth generation failed:", generationDiagnostic(error));
    return res.status(503).json({error: generationMessage(error)});
  }
});
// Share the career generation limiter with repository-based generation.
const { analyzeRepository, RepositoryAnalysisError } = require('../services/github_analysis_service');
router.post('/project-blueprint', requireAuth, limit, async (req, res) => {
  let stage = 'profile';
  try {
    const snapshot = await db.collection('users').doc(req.user.uid).get();
    if (!snapshot.exists) return res.status(404).json({error:'Developer profile not found.'});
    const user = snapshot.data();
    const skills = Array.isArray(user.skills) ? user.skills.filter(s=>typeof s==='string' && s.trim()).slice(0,30).map(s=>s.trim().slice(0,80)) : [];
    if (!skills.length) return res.status(400).json({error:'Add skills to your profile first.'});
    const level = ['Beginner','Intermediate','Advanced'].includes(user.level) ? user.level : 'Unknown';
    stage = 'github_analysis';
    const analysis = await analyzeRepository(req.body?.repository);
    stage = 'gemini_generation';
    const goal = 'Explore my potential';
    const graph = await generateGrowth({skills,level},goal,2,analysis.context);
    stage = 'blueprint_validation';
    const plan = validateGraph({...graph,blueprint:analysis.source});
    return res.json({source:'gemini',goal,...plan});
  } catch(e) {
    if (e instanceof RepositoryAnalysisError) {
      console.warn('Blueprint generation failed:', {stage, code: 'REPOSITORY_ANALYSIS_FAILED', status: e.status, reason: e.message});
      return res.status(e.status).json({error: `${e.message} Your current roadmap is unchanged.`});
    }
    const diagnostic = generationDiagnostic(e);
    console.error('Blueprint generation failed:', {stage, ...diagnostic});
    return res.status(503).json({error: `${generationMessage(e)} Your current roadmap is unchanged.`});
  }
});
const { randomUUID } = require("node:crypto");
const { FieldValue } = require("../config/firebase_admin");
const { validateGraph } = require("../services/growth_graph");
const mutationLimit = createRateLimiter({ maxRequests: 30 });
const graphDoc = uid => db.collection("users").doc(uid).collection("roadmaps").doc("activeGraph");
class GraphConflict extends Error {}
router.post("/graph/save", requireAuth, mutationLimit, async (req, res) => {
  const { goal, plan, expectedRevision } = req.body || {};
  if (!goals.includes(goal) || !(expectedRevision === null || typeof expectedRevision === "string")) return res.status(400).json({error: "Invalid graph request."});
  let validated;
  try {
    validated = validateGraph(plan);
    if (validated.learning?.mode === "concept" && goal !== "Explore my potential") throw new Error("Invalid concept goal");
  } catch (_) { return res.status(400).json({error: "Invalid skill graph."}); }
  try {
    const doc = graphDoc(req.user.uid);
    await db.runTransaction(async tx => {
      const old = await tx.get(doc);
      if ((old.data()?.revision ?? null) !== expectedRevision) throw new GraphConflict("Roadmap changed. Refresh and try again.");
      tx.set(doc, {goal, plan: validated, revision: randomUUID(), completed: {}, updatedAt: FieldValue.serverTimestamp()});
    });
    return res.json({ok: true});
  } catch (e) { return res.status(e instanceof GraphConflict ? 409 : 503).json({error: e instanceof GraphConflict ? e.message : "Unable to save roadmap."}); }
});
router.post("/graph/progress", requireAuth, mutationLimit, async (req, res) => {
  const {revision, nodeId, index, done} = req.body || {};
  if (typeof revision !== "string" || typeof nodeId !== "string" || !Number.isInteger(index) || index < 0 || typeof done !== "boolean") return res.status(400).json({error: "Invalid progress request."});
  try {
    const doc = graphDoc(req.user.uid);
    await db.runTransaction(async tx => {
      const data = (await tx.get(doc)).data();
      if (!data || data.revision !== revision) throw new GraphConflict("Roadmap changed. Refresh and try again.");
      const nodes = validateGraph(data.plan).steps;
      const node = nodes.find(n => n.id === nodeId);
      if (!node || index >= node.objectives.length) throw new GraphConflict("Invalid objective.");
      const completed = Object.assign(Object.create(null), data.completed);
      const complete = n => n.objectives.every((_, i) => (completed[n.id] || []).includes(i));
      if (done && !node.dependencies.every(id => complete(nodes.find(n => n.id === id)))) throw new GraphConflict("Complete prerequisites first.");
      const values = new Set(completed[nodeId] || []);
      if (done) values.add(index); else values.delete(index);
      completed[nodeId] = [...values].sort((a,b) => a-b);
      if (!done && !complete(node)) {
        // Preserve downstream progress by rejecting a change that would invalidate it.
        if (nodes.some(n => n.dependencies.includes(nodeId) && (completed[n.id] || []).length)) throw new GraphConflict("Clear dependent skill progress first.");
      }
      tx.update(doc, {completed: {...completed}, updatedAt: FieldValue.serverTimestamp()});
    });
    return res.json({ok: true});
  } catch (e) { return res.status(e instanceof GraphConflict ? 409 : 503).json({error: e instanceof GraphConflict ? e.message : "Unable to update progress."}); }
});
router.post("/graph/delete", requireAuth, mutationLimit, async (req, res) => {
  const revision = req.body?.revision;
  if (typeof revision !== "string" || !revision) return res.status(400).json({error: "Invalid revision."});
  try {
    const doc = graphDoc(req.user.uid);
    await db.runTransaction(async tx => {
      const old = await tx.get(doc);
      if (!old.exists || old.data().revision !== revision) throw new GraphConflict("Roadmap changed. Refresh and try again.");
      tx.delete(doc);
    });
    return res.json({ok: true});
  } catch (e) { return res.status(e instanceof GraphConflict ? 409 : 503).json({error: e instanceof GraphConflict ? e.message : "Unable to delete roadmap."}); }
});
module.exports = router;
