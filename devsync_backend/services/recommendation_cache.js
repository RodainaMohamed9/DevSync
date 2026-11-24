
const crypto = require("node:crypto");

const CACHE_TTL = 15 * 60 * 1000;
const MAX_ENTRIES = 200;

const cache = new Map();

function createCacheKey({
  userId,
  developerProfile,
  candidateProjects,
  promptVersion,
}) {
  const payload = JSON.stringify({
    userId,
    developerProfile,
    candidateProjects,
    promptVersion,
  });

  return crypto
    .createHash("sha256")
    .update(payload)
    .digest("hex");
}

function getCachedRecommendation(key) {
  const entry = cache.get(key);

  if (!entry) {
    return null;
  }

  if (Date.now() >= entry.expiresAt) {
    cache.delete(key);
    return null;
  }

  return entry.value;
}

function cacheRecommendation(key, value) {
  for (const [entryKey, entry] of cache) {
    if (Date.now() >= entry.expiresAt) {
      cache.delete(entryKey);
    }
  }

  if (
    !cache.has(key) &&
    cache.size >= MAX_ENTRIES
  ) {
    const oldestKey = cache.keys().next().value;
    cache.delete(oldestKey);
  }

  cache.set(key, {
    value,
    expiresAt: Date.now() + CACHE_TTL,
  });
}

module.exports = {
  createCacheKey,
  getCachedRecommendation,
  cacheRecommendation,
};
