const {PlanError}=require('./project_workspace');
const {normalizeLevel}=require('./matching_service');
const clean=(v,max)=>typeof v==='string'?v.trim().slice(0,max):'';
function publicProfile(uid,data){
 if(!data)throw new PlanError('Complete your profile first.',404);
 const displayName=clean(data.displayName,100),username=clean(data.username,30);
 if(!displayName||!username)throw new PlanError('Complete your name and username before enabling discovery.',400);
 let photoUrl=clean(data.photoUrl,1000);
 try{const url=new URL(photoUrl);if(url.protocol!=='https:'||!url.hostname||url.username||url.password)photoUrl='';}catch{photoUrl='';}
 const level=normalizeLevel(data.level);
 const skills=Array.isArray(data.skills)?[...new Set(data.skills.map(s=>clean(s,50)).filter(Boolean))].slice(0,50):[];
 return {uid,displayName,username,githubUsername:clean(data.githubUsername,100),photoUrl,bio:clean(data.bio,1000),level,skills};
}
// Only copy an explicitly shared, bounded image; never copy account data wholesale.
function publicAvatar(data){
 const encoded=typeof data?.photoBase64==='string'?data.photoBase64.trim():'';
 if(!encoded||encoded.length>409600||!/^[A-Za-z0-9+/]+={0,2}$/.test(encoded)||encoded.length%4!==0)return '';
 const bytes=Buffer.from(encoded,'base64');
 if(!bytes.length||bytes.length>300*1024||bytes.toString('base64')!==encoded)return '';
 const png=bytes.length>=8&&bytes.subarray(0,8).equals(Buffer.from([137,80,78,71,13,10,26,10]));
 const jpeg=bytes.length>=3&&bytes[0]===255&&bytes[1]===216&&bytes[2]===255;
 const webp=bytes.length>=12&&bytes.toString('ascii',0,4)==='RIFF'&&bytes.toString('ascii',8,12)==='WEBP';
 return png||jpeg||webp?encoded:'';
}
// Explicit consent comes only from the requested setting or a previously
// shared photo document. A profile refresh must never opt a user in.
function resolvePhotoSharing(data, includePhoto, previousPhoto){
 const requested=includePhoto??(previousPhoto?.enabled===true);
 const avatar=requested?publicAvatar(data):'';
 if(includePhoto===true&&!avatar){
  throw new PlanError('Upload a supported profile photo before sharing it.',400);
 }
 return {uploadedPhotoShared:Boolean(avatar),avatar};
}
module.exports={publicProfile,publicAvatar,resolvePhotoSharing};
