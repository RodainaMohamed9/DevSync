const express=require('express');
const {requireAuth}=require('../middleware/auth_middleware');
const {createRateLimiter}=require('../middleware/rate_limit');
const {db,FieldValue}=require('../config/firebase_admin');
const {PlanError}=require('../services/project_workspace');
const {publicProfile}=require('../services/public_profile');
const router=express.Router();
router.post('/visibility',requireAuth,createRateLimiter({maxRequests:10}),async(req,res)=>{
 const enabled=req.body?.enabled;
 if(typeof enabled!=='boolean')return res.status(400).json({error:'Invalid visibility preference.'});
 const uid=req.user.uid;
 try{
  const ref=db.collection('publicProfiles').doc(uid);
  if(!enabled)await ref.delete();
  else await db.runTransaction(async tx=>{
   const user=await tx.get(db.collection('users').doc(uid));
   const profile=publicProfile(uid,user.exists?user.data():null);
   tx.set(ref,{...profile,updatedAt:FieldValue.serverTimestamp()});
  });
  return res.json({ok:true,enabled});
 }catch(e){if(e instanceof PlanError)return res.status(e.status).json({error:e.message});console.error('Profile visibility failed:',e.code||e.name);return res.status(503).json({error:'Unable to update profile visibility. Please try again.'});}
});
module.exports=router;
