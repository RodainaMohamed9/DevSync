const { auth } = require("../config/firebase_admin");

async function requireAuth(req, res, next) {
  const authorization = req.headers.authorization || "";

  if (!authorization.startsWith("Bearer ")) {
    return res.status(401).json({
      error: "Authentication required.",
    });
  }

  const token = authorization.slice(7).trim();

  if (!token) {
    return res.status(401).json({
      error: "Missing authentication token.",
    });
  }

  try {
    const decodedToken = await auth.verifyIdToken(token, true);

    if (!decodedToken.email_verified) {
      return res.status(403).json({
        error: "Email verification required.",
      });
    }

    req.user = decodedToken;

    return next();
  } catch {
    return res.status(401).json({
      error: "Invalid or expired authentication token.",
    });
  }
}

module.exports = { requireAuth };