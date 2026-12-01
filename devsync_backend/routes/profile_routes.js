const express=require('express');
const {requireAuth}=require('../middleware/auth_middleware');
const {createRateLimiter}=require('../middleware/rate_limit');
const {db,FieldValue}=require('../config/firebase_admin');
const {PlanError}=require('../services/project_workspace');
const {publicProfile,resolvePhotoSharing}=require('../services/public_profile');
const router=express.Router();
const limiter=createRateLimiter({maxRequests:10});
async function update(req,res,refreshOnly){
 const enabled=req.body?.enabled;
 const includePhoto=req.body?.includePhoto;
 if((!refreshOnly&&typeof enabled!=='boolean')||(includePhoto!==undefined&&typeof includePhoto!=='boolean'))return res.status(400).json({error:'Invalid visibility preference.'});
 const uid=req.user.uid;
 try{
  const ref=db.collection('publicProfiles').doc(uid);
  const photoRef=db.collection('publicProfilePhotos').doc(uid);
  const published=await db.runTransaction(async tx=>{
   const current=await tx.get(ref);
   const photo=await tx.get(photoRef);
   if(refreshOnly&&!current.exists)return false;
   if(!refreshOnly&&!enabled){tx.delete(ref);tx.delete(photoRef);return false;}
   const user=await tx.get(db.collection('users').doc(uid));
   const data=user.exists?user.data():null;
   const profile=publicProfile(uid,data);
   const sharing=resolvePhotoSharing(data,includePhoto,current.exists?photo.data():null);
   tx.set(ref,{...profile,uploadedPhotoShared:sharing.uploadedPhotoShared,updatedAt:FieldValue.serverTimestamp()});
   if(sharing.uploadedPhotoShared)tx.set(photoRef,{enabled:true,photoBase64:sharing.avatar,updatedAt:FieldValue.serverTimestamp()});
   else tx.delete(photoRef);
   return true;
  });
  return res.json({ok:true,enabled:published});
 }catch(e){if(e instanceof PlanError)return res.status(e.status).json({error:e.message});console.error('Profile visibility failed:',e.code||e.name);return res.status(503).json({error:'Unable to update profile visibility. Please try again.'});}
}
router.post('/visibility',requireAuth,limiter,(req,res)=>update(req,res,false));
router.post('/refresh',requireAuth,limiter,(req,res)=>update(req,res,true));
module.exports=router;
