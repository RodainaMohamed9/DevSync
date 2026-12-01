const { validateLearning } = require("./learning_preferences");
// Version 2 contract: stable node IDs, topologically ordered prerequisites.
const text = (value, max) => {
  if (typeof value !== "string" || !value.trim() || value.trim().length > max) {
    throw new Error("Invalid graph text");
  }
  return value.trim();
};
const str = { type: "STRING" };
const strings = (min, max) => ({ type: "ARRAY", minItems: min, maxItems: max, items: str });
const graphSchema = {
  type: "OBJECT", required: ["title", "insight", "steps"],
  properties: {
    title: str, insight: str,
    steps: { type: "ARRAY", minItems: 8, maxItems: 15, items: {
      type: "OBJECT", required: ["id", "skill", "reason", "task", "dependencies", "objectives"],
      properties: { id: str, skill: str, reason: str, task: str,
        dependencies: strings(0, 4), objectives: strings(2, 4) }
    } }
  }
};
function validateGraph(raw) {
  if (!raw || !Array.isArray(raw.steps) || raw.steps.length < 8 || raw.steps.length > 15) throw new Error("Invalid graph size");
  const seen = new Set(), skills = new Set();
  const steps = raw.steps.map(node => {
    const id = text(node.id, 32), skill = text(node.skill, 80);
    if (!/^[a-z][a-z0-9_-]*$/.test(id) || seen.has(id) || skills.has(skill.toLowerCase())) throw new Error("Duplicate or invalid graph node");
    if (!Array.isArray(node.dependencies) || node.dependencies.length > 4 || new Set(node.dependencies).size !== node.dependencies.length || node.dependencies.some(d => !seen.has(d))) throw new Error("Invalid prerequisite order");
    if (!Array.isArray(node.objectives) || node.objectives.length < 2 || node.objectives.length > 4) throw new Error("Invalid objectives");
    const objectives = node.objectives.map(o => text(o, 160));
    if (new Set(objectives.map(o => o.toLowerCase())).size !== objectives.length) throw new Error("Duplicate objectives");
    seen.add(id); skills.add(skill.toLowerCase());
    return {id, skill, reason: text(node.reason, 300), task: text(node.task, 400), dependencies: [...node.dependencies], objectives};
  });
  const parents = new Set(steps.flatMap(n => n.dependencies));
  if (steps.filter(n => !parents.has(n.id)).length !== 1 || !steps.some(n => n.dependencies.length > 1)) throw new Error("Graph must converge into a capstone");
  const children = new Map();
  for (const n of steps) for (const d of n.dependencies) children.set(d, (children.get(d) || 0) + 1);
  if (![...children.values()].some(n => n > 1) && steps.filter(n => !n.dependencies.length).length < 2) throw new Error("Graph must contain parallel learning paths");
  const result = {schemaVersion: 2, title: text(raw.title, 100), insight: text(raw.insight, 600), steps};
  if (raw.learning != null) {
    if (raw.blueprint != null) throw new Error("Conflicting roadmap sources");
    result.learning = validateLearning(raw.learning);
  }
  if (raw.blueprint != null) {
    const b = raw.blueprint;
    const repository = text(b.repository, 141);
    const commit = text(b.commit, 40);
    if (!/^[A-Za-z0-9-]{1,39}\/[A-Za-z0-9_.-]{1,100}$/.test(repository) || repository.split('/').some(p=>p==='.'||p==='..') || !/^[a-f0-9]{40}$/.test(commit)) throw new Error('Invalid blueprint source');
    const allowed = ['metadata','commit','README','languages','root structure','pubspec.yaml','package.json','requirements.txt','pyproject.toml','go.mod','Cargo.toml'];
    if (!Array.isArray(b.evidence) || b.evidence.length < 3 || b.evidence.length > allowed.length || new Set(b.evidence).size !== b.evidence.length || !b.evidence.includes('metadata') || !b.evidence.includes('commit') || b.evidence.some(e=>!allowed.includes(e))) throw new Error('Invalid blueprint evidence');
    result.blueprint = {repository,commit,evidence:[...b.evidence]};
  }
  return result;
}
module.exports = { graphSchema, validateGraph };
