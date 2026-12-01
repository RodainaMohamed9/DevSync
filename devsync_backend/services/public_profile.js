const {PlanError}=require('./project_workspace');
const clean=(v,max)=>typeof v==='string'?v.trim().slice(0,max):'';
function publicProfile(uid,data){
 if(!data)throw new PlanError('Complete your profile first.',404);
 const displayName=clean(data.displayName,100),username=clean(data.username,30);
 if(!displayName||!username)throw new PlanError('Complete your name and username before enabling discovery.',400);
 let photoUrl=clean(data.photoUrl,1000);
 try{const url=new URL(photoUrl);if(url.protocol!=='https:'||!url.hostname||url.username||url.password)photoUrl='';}catch{photoUrl='';}
 const level=['Beginner','Intermediate','Advanced'].find(l=>l.toLowerCase()===clean(data.level,30).toLowerCase())||'Unknown';
 const skills=Array.isArray(data.skills)?[...new Set(data.skills.map(s=>clean(s,50)).filter(Boolean))].slice(0,50):[];
 return {uid,displayName,username,githubUsername:clean(data.githubUsername,100),photoUrl,bio:clean(data.bio,1000),level,skills};
}
module.exports={publicProfile};
