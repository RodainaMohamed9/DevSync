const test = require("node:test");
const assert = require("node:assert/strict");
const { validateGraph } = require("../services/growth_graph");
function fixture() {
 const deps = [[],["n0"],["n0"],["n1"],["n2"],["n3"],["n4"],["n5","n6"]];
 return {title:"Test graph", insight:"Test insight", steps:deps.map((dependencies,i)=>({id:`n${i}`,skill:`Skill ${i}`,reason:"Reason",task:"Task",objectives:["Objective A","Objective B"],dependencies}))};
}
test("valid branched graph",()=>assert.equal(validateGraph(fixture()).schemaVersion,2));
for (const [name, mutate] of [
 ["cycle",g=>g.steps[0].dependencies=["n7"]],
 ["missing dependency",g=>g.steps[1].dependencies=["missing"]],
 ["duplicate id",g=>g.steps[1].id="n0"],
 ["duplicate skill",g=>g.steps[1].skill=g.steps[0].skill],
 ["disconnected leaf",g=>g.steps[7].dependencies=["n5"]],
 ["duplicate objective",g=>g.steps[0].objectives=["Same","Same"]],
 ["too few nodes",g=>g.steps.pop()]
]) test(name,()=>{const g=fixture();mutate(g);assert.throws(()=>validateGraph(g));});
