const test = require('node:test');
const assert = require('node:assert/strict');
const {generateGrowth,generationDiagnostic,generationMessage} = require('../services/growth_service');
const profile={skills:['Dart'],level:'Intermediate'};
const context={repository:'example/project',languages:['Dart']};
const fixture=()=>({title:'Build a Flutter app',insight:'Example learning plan',steps:[[],['n0'],['n0'],['n1'],['n2'],['n3'],['n4'],['n5','n6']].map((dependencies,i)=>({id:`n${i}`,skill:`Skill ${i}`,reason:'Reason',task:'Task',objectives:['Objective A','Objective B'],dependencies}))});
const response=(graph)=>({data:{candidates:[{finishReason:'STOP',content:{parts:[{text:JSON.stringify(graph)}]}}]}});
const run=(client)=>generateGrowth(profile,'Explore my potential',2,context,{client,key:'test-only'});
test('valid graph returns without another provider request',async()=>{let calls=0;const graph=await run({post:async()=>{calls++;return response(fixture());}});assert.equal(graph.schemaVersion,2);assert.equal(calls,1);});
test('invalid graph gets one repair attempt with bounded total timeout',async()=>{const calls=[];const graph=await run({post:async(url,body,options)=>{calls.push({body,options});if(calls.length===1){const invalid=fixture();invalid.steps[1].dependencies=['missing'];return response(invalid);}return response(fixture());}});assert.equal(graph.steps.length,8);assert.equal(calls.length,2);assert.match(calls[1].body.contents[0].parts[0].text,/Invalid prerequisite order/);assert.ok(calls[1].options.timeout<=calls[0].options.timeout);});
test('two invalid graphs fail safely without third attempt or weakening validation',async()=>{let calls=0;await assert.rejects(run({post:async()=>{calls++;return response({steps:[]});}}),e=>e.code==='GEMINI_INVALID_GRAPH'&&e.validation==='Invalid graph size');assert.equal(calls,2);});
test('provider quota failures are not retried and diagnostics omit credentials',async()=>{let calls=0;await assert.rejects(run({post:async()=>{calls++;throw {response:{status:429,data:{error:{message:'private-key-example'}}}};}}),e=>{assert.equal(e.code,'GEMINI_RATE_LIMIT');assert.equal(generationDiagnostic(e).providerStatus,429);assert.doesNotMatch(JSON.stringify(generationDiagnostic(e)),/private-key-example/);assert.match(generationMessage(e),/usage limit/);return true;});assert.equal(calls,1);});
test('blocked content is not retried',async()=>{let calls=0;await assert.rejects(run({post:async()=>{calls++;return {data:{candidates:[{finishReason:'SAFETY'}]}};}}),{code:'GEMINI_BLOCKED'});assert.equal(calls,1);});
test('invalid JSON is repaired once',async()=>{let calls=0;const graph=await run({post:async()=>++calls===1?{data:{candidates:[{finishReason:'STOP',content:{parts:[{text:'not JSON'}]}}]}}:response(fixture())});assert.equal(graph.steps.length,8);assert.equal(calls,2);});
test('missing AI configuration fails before contacting provider',async()=>{await assert.rejects(generateGrowth(profile,'Explore my potential',2,context,{key:'',client:{post:async()=>assert.fail('network should not be called')}}),{code:'GEMINI_KEY_MISSING'});});
test('503 switches to the fallback model', async () => {
  const calls = [];

  const graph = await generateGrowth(
    profile,
    'Explore my potential',
    2,
    context,
    {
      key: 'test-only',
      models: [
        'gemini-3.5-flash-lite',
        'gemini-3.8-flash'
      ],
      client: {
        post: async (url) => {
          calls.push(url);

          if (calls.length === 1) {
            throw {
              response: { status: 503 }
            };
          }

          return response(fixture());
        }
      }
    }
  );

  assert.equal(calls.length, 2);
  assert.match(calls[0], /gemini-3.5-flash-lite/);
  assert.match(calls[1], /gemini-3.8-flash/);
  assert.equal(graph.steps.length, 8);
});