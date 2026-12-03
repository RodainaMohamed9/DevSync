const test = require('node:test');
const assert = require('node:assert/strict');
const {parseMessage, sendProjectMessage, MAX_IMAGE_BYTES} = require('../services/project_chat');
const {syncAcceptedWorkspace} = require('../services/workspace_membership');
const id = 'AbCdEfGhIjKlMnOpQrSt';
// Valid 1x1 PNG fixture (no actual network/storage dependency).
const imageBase64 = 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+jZJ0AAAAASUVORK5CYII=';
const stamp = () => 'server-time';
function fixture({status='open', workspace=true, project=true, existing=null}={}) {
  const writes=[];
  const ref=path=>({path,collection:name=>collection(`${path}/${name}`)});
  const collection=path=>({doc:key=>ref(`${path}/${key}`)});
  const docs=new Map();
  if(project) docs.set('projects/p',{ownerId:'owner',status});
  if(workspace) docs.set('projectWorkspaces/p',{memberIds:['owner','member'],members:[{uid:'owner',name:'Owner'},{uid:'member',name:'Contributor'}]});
  if(existing) docs.set(`projectWorkspaces/p/messages/${id}`,existing);
  const db={collection,runTransaction:async fn=>{
    const staged=[];let writing=false;
    const result=await fn({get:async r=>{assert.equal(writing,false,'all reads before writes');return {exists:docs.has(r.path),data:()=>docs.get(r.path)};},
      create:(r,data)=>{writing=true;staged.push({op:'create',path:r.path,data});},
      update:(r,data)=>{writing=true;staged.push({op:'update',path:r.path,data});}});
    for(const item of staged){if(item.op==='create')assert.ok(!docs.has(item.path));docs.set(item.path,{...docs.get(item.path),...item.data});}
    writes.push(...staged);return result;
  }};
  return {db,writes,docs};
}
test('valid text and small PNG parse; whitespace trimmed',()=>{
 assert.equal(parseMessage({messageId:id,text:'  hello  '}).text,'hello');
 assert.equal(parseMessage({messageId:id,text:'',imageBase64}).image.contentType,'image/png');
});
test('invalid payloads, spoofed sender, oversized text, URL and malformed image rejected',()=>{
 for(const input of [null,{messageId:'bad',text:'a'},{messageId:id,text:' '},{messageId:id,text:'a',senderId:'owner'},{messageId:id,text:'a'.repeat(2001)},{messageId:id,text:'',imageBase64:'https://example.com/a.png'},{messageId:id,text:'',imageBase64:Buffer.from('not an image').toString('base64')},{messageId:id,text:'',imageBase64:Buffer.alloc(MAX_IMAGE_BYTES+1).toString('base64')}])
   assert.throws(()=>parseMessage(input),e=>e.status===400);
});
test('member can send a message with server-derived identity and a private attachment',async()=>{
 const {db,writes,docs}=fixture();
 assert.deepEqual(await sendProjectMessage(db,'p','member',{messageId:id,text:'hi',imageBase64},stamp),{ok:true,messageId:id});
 const m=docs.get(`projectWorkspaces/p/messages/${id}`);
 assert.equal(m.senderId,'member');assert.equal(m.senderName,'Contributor');assert.equal(m.hasImage,true);assert.deepEqual(m.readBy,['member']);assert.equal(m.createdAt,'server-time');
 assert.equal(m.base64,undefined);assert.equal(m.imageUrl,undefined);
 assert.equal(docs.get(`projectWorkspaces/p/chatAttachments/${id}`).base64,imageBase64);
 assert.equal(writes.length,3);assert.equal(writes.at(-1).path,'projectWorkspaces/p');
});
test('text-only send creates no attachment',async()=>{
 const {db,writes,docs}=fixture();await sendProjectMessage(db,'p','owner',{messageId:id,text:'hello'},stamp);
 assert.equal(docs.get(`projectWorkspaces/p/messages/${id}`).hasImage,false);assert.equal(writes.length,2);
});
test('nonmember, missing project/workspace, or closed project cannot send',async()=>{
 for(const [opts,uid,status] of [[{},'stranger',403],[{project:false},'owner',404],[{workspace:false},'owner',404],[{status:'closed'},'owner',409]]){
  const {db,writes}=fixture(opts);await assert.rejects(sendProjectMessage(db,'p',uid,{messageId:id,text:'hello'},stamp),e=>e.status===status);assert.equal(writes.length,0);
 }
});
test('identical retry creates one message; changed content or another sender cannot reuse ID',async()=>{
 const {db,writes}=fixture();const input={messageId:id,text:'hello',imageBase64};
 await sendProjectMessage(db,'p','member',input,stamp);await sendProjectMessage(db,'p','member',input,stamp);assert.equal(writes.length,3);
 await assert.rejects(sendProjectMessage(db,'p','member',{...input,text:'other'},stamp),e=>e.status===409);
 await assert.rejects(sendProjectMessage(db,'p','owner',input,stamp),e=>e.status===409);assert.equal(writes.length,3);
});
test('acceptance grants membership and preserves plan tasks and revision',async()=>{
 const project={ownerId:'owner',ownerName:'Owner',title:'Project',status:'open',requiredSkills:['Dart'],description:'desc',difficulty:'Beginner',contributionType:'General',repositoryUrl:''};
 const rows=[{id:'request',data:()=>({receiverId:'owner',senderId:'member',senderName:'Contributor',status:'pending'})},{id:'declined',data:()=>({receiverId:'owner',senderId:'no',status:'declined'})}];
 const plan={tasks:[{id:'task'}],revision:'r1',chatUpdatedAt:'old'};const writes=[];
 const db={collection:path=>({doc:id=>({path:`${path}/${id}`}),where:()=>({limit:()=>({path:'requests'})})})};
 const tx={get:async r=>r.path==='requests'?{size:rows.length,docs:rows}:{exists:true,data:()=>plan},update:(r,data)=>writes.push({path:r.path,data}),create:()=>assert.fail('existing plan must not be replaced')};
 await syncAcceptedWorkspace(tx,db,'p',project,'request',stamp);
 assert.deepEqual(writes[0].data.memberIds,['owner','member']);assert.equal(writes[0].data.tasks,undefined);assert.equal(writes[0].data.revision,undefined);assert.equal(writes[0].data.chatUpdatedAt,undefined);
});

test('image dimensions are bounded even for small encoded payloads',()=>{const bytes=Buffer.from(imageBase64,'base64');bytes.writeUInt32BE(10000,16);assert.throws(()=>parseMessage({messageId:id,text:'',imageBase64:bytes.toString('base64')}),e=>e.status===400);});
