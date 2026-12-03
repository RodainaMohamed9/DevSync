const test = require('node:test');
const assert = require('node:assert/strict');
const {deleteOwnedProject} = require('../services/project_deletion');
const {buildInboxEvent} = require('../services/notification_inbox');
function fixture({owner='owner', exists=true, savedCount=1, messageCount=2, attachmentCount=1, attachmentData='a'}={}) {
 const deleted=[];
 const ref=path=>({path,id:path.split('/').at(-1),collection:name=>collection(`${path}/${name}`)});
 const collection=path=>({doc:id=>ref(`${path}/${id}`),limit:n=>({path,n}),where:(field,op,value)=>({limit:n=>({path,field,value,n})})});
 const doc=(path,data)=>({ref:ref(path),id:path.split('/').at(-1),data:()=>data});
 const request={projectId:'p',senderId:'member',receiverId:'owner'};
 const rows={'projectWorkspaces/p/messages':Array.from({length:messageCount},(_,i)=>doc(`projectWorkspaces/p/messages/m${i}`,{})),'projectWorkspaces/p/chatAttachments':Array.from({length:attachmentCount},(_,i)=>doc(`projectWorkspaces/p/chatAttachments/m${i}`,{base64:attachmentData})),requests:[doc('requests/r',request)],savedProjects:[...Array.from({length:savedCount},(_,i)=>doc(`users/u${i}/savedProjects/s`,{projectId:'p',source:'devsync'})),doc('users/u/savedProjects/github',{projectId:'p',source:'github'})],recommendationFeedback:[doc('users/u/recommendationFeedback/f',{projectId:'p',projectSource:'devsync'})]};
 const db={collection,collectionGroup:collection,runTransaction:async fn=>{
  const writes=[];const result=await fn({get:async target=>target.path==='projects/p'?{exists,data:()=>({ownerId:owner})}:target.path==='projectWorkspaces/p'?{exists:true,data:()=>({ownerId:owner})}:{docs:rows[target.path].slice(0,target.n),size:Math.min(rows[target.path].length,target.n)},delete:r=>writes.push(r.path)});deleted.push(...writes);return result;
 }};
 return {db,deleted,request};
}
test('owner deletes project, workspace, requests, inbox events and references but preserves GitHub entries',async()=>{
 const {db,deleted,request}=fixture();assert.deepEqual(await deleteOwnedProject(db,'p','owner'),{ok:true,projectId:'p'});
 for(const path of ['projects/p','projectWorkspaces/p','requests/r','requests/r/notificationEvents/created','users/u0/savedProjects/s','users/u/recommendationFeedback/f','projectWorkspaces/p/messages/m0','projectWorkspaces/p/messages/m1','projectWorkspaces/p/chatAttachments/m0'])assert.ok(deleted.includes(path),path);
 for(const event of ['created','accepted','declined']) {const item=buildInboxEvent({requestId:'r',event,request});assert.ok(deleted.includes(`users/${item.recipientId}/notifications/${item.id}`));}
 assert.ok(!deleted.includes('users/u/savedProjects/github'));
});
test('non-owner cannot delete anything',async()=>{const {db,deleted}=fixture();await assert.rejects(deleteOwnedProject(db,'p','member'),e=>e.status===403);assert.equal(deleted.length,0);});
test('missing project and invalid ID are rejected',async()=>{const {db,deleted}=fixture({exists:false});await assert.rejects(deleteOwnedProject(db,'p','owner'),e=>e.status===404);await assert.rejects(deleteOwnedProject(db,'bad/id','owner'),e=>e.status===400);assert.equal(deleted.length,0);});
test('oversized cleanup fails before any write',async()=>{const {db,deleted}=fixture({savedCount:401});await assert.rejects(deleteOwnedProject(db,'p','owner'),e=>e.status===409);assert.equal(deleted.length,0);});

test('too many chat messages rejects deletion atomically',async()=>{const {db,deleted}=fixture({messageCount:401});await assert.rejects(deleteOwnedProject(db,'p','owner'),e=>e.status===409);assert.equal(deleted.length,0);});
test('attachment byte budget rejects deletion atomically',async()=>{const {db,deleted}=fixture({attachmentCount:30,attachmentData:'a'.repeat(150000)});await assert.rejects(deleteOwnedProject(db,'p','owner'),e=>e.status===409);assert.equal(deleted.length,0);});
