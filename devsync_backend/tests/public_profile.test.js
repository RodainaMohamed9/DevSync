const test=require('node:test');const assert=require('node:assert/strict');const {publicProfile}=require('../services/public_profile');
test('only public allowlisted fields are copied and legacy level normalized',()=>{const p=publicProfile('verified-user',{uid:'spoof',displayName:'Name',username:'dev',level:' intermediate ',skills:[' Dart ','Dart',42],email:'private',token:'secret',privateRepositories:['private'],photoBase64:'private'});assert.equal(p.uid,'verified-user');assert.equal(p.level,'Intermediate');assert.deepEqual(p.skills,['Dart']);assert.deepEqual(Object.keys(p).sort(),['uid','displayName','username','githubUsername','photoUrl','bio','level','skills'].sort());});
test('invalid levels and unsafe avatar URLs are sanitized',()=>{const p=publicProfile('uid',{displayName:'Name',username:'dev',level:'legacy',photoUrl:'https://name:password@example.com/a'});assert.equal(p.level,'Unknown');assert.equal(p.photoUrl,'');});
test('missing profile and identity fields produce actionable errors',()=>{assert.throws(()=>publicProfile('uid',null),{status:404});assert.throws(()=>publicProfile('uid',{displayName:'Name'}),{status:400});});

test('profile and matching accept the actual experience labels',()=>{const {normalizeLevel}=require('../services/matching_service');for(const [level,expected] of [['Mid-level','Intermediate'],['Senior','Advanced'],['mid level','Intermediate'],['Beginner','Beginner']]){assert.equal(normalizeLevel(level),expected);assert.equal(publicProfile('uid',{displayName:'Name',username:'dev',level}).level,expected);}});
test('avatar extraction is bounded and only accepts supported image signatures',()=>{const {publicAvatar}=require('../services/public_profile');const png=Buffer.from([137,80,78,71,13,10,26,10]).toString('base64');assert.equal(publicAvatar({photoBase64:png}),png);assert.equal(publicAvatar({photoBase64:Buffer.from('not an image').toString('base64')}),'');assert.equal(publicAvatar({photoBase64:'A'.repeat(409604)}),'');assert.equal(publicAvatar({photoBase64:'data:image/png;base64,'+png}),'');assert.equal(publicAvatar({}), '');});


test('photo sharing defaults to off and requires explicit consent or previous sharing',()=>{
 const {resolvePhotoSharing}=require('../services/public_profile');
 const photoBase64=Buffer.from([137,80,78,71,13,10,26,10]).toString('base64');
 const data={photoBase64};
 assert.deepEqual(resolvePhotoSharing(data,undefined,null),{uploadedPhotoShared:false,avatar:''});
 assert.deepEqual(resolvePhotoSharing(data,true,null),{uploadedPhotoShared:true,avatar:photoBase64});
 assert.deepEqual(resolvePhotoSharing(data,undefined,{enabled:true}),{uploadedPhotoShared:true,avatar:photoBase64});
 assert.deepEqual(resolvePhotoSharing(data,false,{enabled:true}),{uploadedPhotoShared:false,avatar:''});
});
test('missing or unsupported photo cannot be explicitly shared or falsely reported as shared',()=>{
 const {resolvePhotoSharing}=require('../services/public_profile');
 assert.throws(()=>resolvePhotoSharing({},true,null),{status:400});
 assert.throws(()=>resolvePhotoSharing({photoBase64:'invalid'},true,null),{status:400});
 assert.deepEqual(resolvePhotoSharing({},undefined,{enabled:true}),{uploadedPhotoShared:false,avatar:''});
});
