class RepositoryAnalysisError extends Error {
  constructor(message, status = 400) { super(message); this.status = status; }
}
const manifestNames = ['pubspec.yaml', 'package.json', 'requirements.txt', 'pyproject.toml', 'go.mod', 'Cargo.toml'];
function repositoryName(value) {
  if (typeof value !== 'string' || value.length > 141 || !/^[A-Za-z0-9-]{1,39}\/[A-Za-z0-9_.-]{1,100}$/.test(value)) {
    throw new RepositoryAnalysisError('Invalid GitHub repository.');
  }
  if (value.split('/').some(p => p === '.' || p === '..')) throw new RepositoryAnalysisError('Invalid GitHub repository.');
  return value;
}
const clean = (v, max) => typeof v === 'string' ? v.trim().slice(0,max) : '';
const safeNames = (items, max=30) => [...new Set(items.filter(v => typeof v === 'string' && /^[\w@./+-]{1,80}$/.test(v)))].slice(0,max);
function decodeFile(file) {
  if (!file || file.type !== 'file' || file.encoding !== 'base64' || !Number.isInteger(file.size) || file.size < 0 || file.size > 32768 || typeof file.content !== 'string' || file.content.length > 48000) return null;
  const data = Buffer.from(file.content, 'base64');
  return data.length === file.size ? data.toString('utf8') : null;
}
function dependencies(name, content) {
  if (name === 'package.json') {
    try { const p = JSON.parse(content); return safeNames([...Object.keys(p.dependencies || {}), ...Object.keys(p.devDependencies || {})]); } catch { return []; }
  }
  if (name === 'requirements.txt') return safeNames(content.split(/\r?\n/).map(l => l.trim().match(/^([A-Za-z0-9_.-]+)(?:\s*(?:[<>=!~;\[]|$))/)?.[1]));
  if (name === 'pubspec.yaml') {
    let section = false; const result=[];
    for (const line of content.split(/\r?\n/)) {
      if (/^\S/.test(line)) section = /^(dependencies|dev_dependencies):\s*(?:#.*)?$/.test(line);
      if (section) { const m=line.match(/^ {2}([A-Za-z0-9_]+):/); if(m) result.push(m[1]); }
    }
    return safeNames(result);
  }
  // Presence is evidence for these ecosystems; do not send raw manifests or scripts.
  return [];
}
const cache = new Map();
const pending = new Map();
const TTL = 15 * 60 * 1000;
async function analyzeRepository(value, {client} = {}) {
  client ??= require('axios');
  const name = repositoryName(value);
  const key = name.toLowerCase();
  const cached = cache.get(key);
  if (cached && cached.expires > Date.now()) return cached.value;
  if (pending.has(key)) return pending.get(key);
  const run = async () => {
    const prefix = `https://api.github.com/repos/${name}`;
    // Deliberately no token: even if the server has access to private repositories,
    // the analysis endpoint must never read them. No arbitrary URL or redirects.
    const get = async (suffix, optional=false) => {
      try {
        const {data}=await client.get(prefix+suffix,{headers:{Accept:'application/vnd.github+json','User-Agent':'DevSync-Blueprint'},timeout:3000,maxRedirects:0,maxContentLength:131072});
        return data;
      } catch(e) {
        if(optional) return null;
        const status=e.response?.status;
        if(status===404) throw new RepositoryAnalysisError('Public repository not found.',404);
        if(status===403||status===429) throw new RepositoryAnalysisError('GitHub rate limit or access restriction. Try again later.',503);
        throw new RepositoryAnalysisError('GitHub analysis temporarily unavailable.',503);
      }
    };
    const repo=await get('');
    if(repo?.private !== false || (repo.visibility && repo.visibility !== 'public') || !repo.default_branch) throw new RepositoryAnalysisError('Only public GitHub repositories are supported.',404);
    const fullName=repositoryName(repo.full_name);
    const commit=await get('/git/ref/heads/'+repo.default_branch.split('/').map(encodeURIComponent).join('/'));
    const sha=commit?.object?.sha;
    if(typeof sha!=='string'||!/^[a-f0-9]{40}$/.test(sha)) throw new RepositoryAnalysisError('Repository revision unavailable.',503);
    const ref='?ref='+sha;
    const [readme, languages, root, ...files]=await Promise.all([
      get('/readme'+ref,true),get('/languages',true),get('/contents'+ref,true),...manifestNames.map(n=>get('/contents/'+n+ref,true))
    ]);
    const evidence=['metadata','commit'];
    const manifestDependencies={};
    const excerpt=decodeFile(readme);
    if(excerpt!==null) evidence.push('README');
    const languageNames=languages&&typeof languages==='object'&&!Array.isArray(languages)?Object.keys(languages).filter(s=>/^[A-Za-z0-9+# .-]{1,40}$/.test(s)).slice(0,15):[];
    if(languageNames.length) evidence.push('languages');
    const rootNames=Array.isArray(root)?safeNames(root.map(f=>f?.name),40):[];
    if(rootNames.length) evidence.push('root structure');
    files.forEach((f,i)=>{const content=decodeFile(f);if(content!==null){evidence.push(manifestNames[i]);manifestDependencies[manifestNames[i]]=dependencies(manifestNames[i],content);}});
    if(evidence.length===2) throw new RepositoryAnalysisError('Not enough repository evidence to generate a useful blueprint. Try another project or retry later.',422);
    const source={repository:fullName,commit:sha,evidence};
    const result={source,context:{repository:fullName,description:clean(repo.description,500),primaryLanguage:clean(repo.language,40),languages:languageNames,topics:safeNames(Array.isArray(repo.topics)?repo.topics:[],15),rootNames,manifestDependencies,readmeExcerpt:clean(excerpt,6000),evidence,license:clean(repo.license?.spdx_id,50)}};
    for(const [k,v] of cache) if(v.expires<=Date.now()) cache.delete(k);
    if(cache.size>=50) cache.delete(cache.keys().next().value);
    cache.set(key,{value:result,expires:Date.now()+TTL});
    return result;
  };
  const request=run(); pending.set(key,request);
  try{return await request;}finally{pending.delete(key);}
}
module.exports={analyzeRepository,repositoryName,decodeFile,dependencies,RepositoryAnalysisError};
