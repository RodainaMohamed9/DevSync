const MAX_TRACKED_USERS = 2000;
function createRateLimiter({ maxRequests = 10, windowMs = 60000 } = {}) {
  const buckets = new Map();
  return function rateLimit(req, res, next) {
    const uid = req.user?.uid;
    if (!uid) return res.status(401).json({ message: "Authentication required." });
    const now = Date.now();
    for (const [key, bucket] of buckets) {
      if (bucket.resetAt <= now) buckets.delete(key);
    }
    let bucket = buckets.get(uid);
    if (!bucket) {
      if (buckets.size >= MAX_TRACKED_USERS) {
        res.set("Retry-After", "60");
        return res.status(503).json({ message: "Server is busy. Please try again." });
      }
      bucket = { count: 0, resetAt: now + windowMs };
      buckets.set(uid, bucket);
    }
    if (bucket.count >= maxRequests) {
      const retryAfter = Math.max(1, Math.ceil((bucket.resetAt - now) / 1000));
      res.set("Retry-After", String(retryAfter));
      return res.status(429).json({ message: "Too many requests. Please try again shortly.", retryAfter });
    }
    bucket.count++;
    return next();
  };
}
module.exports = { createRateLimiter };
