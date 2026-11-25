const express = require("express");

const {
  requireAuth,
} = require("../middleware/auth_middleware");

const {
  db,
} = require("../config/firebase_admin");

const {
  getRecommendations,
} = require("../services/recommendation_service");

const { createRateLimiter } = require("../middleware/rate_limit");
const router = express.Router();
const rateLimit = createRateLimiter({ maxRequests: 3 });

const MAX_CANDIDATES = 130;

router.post("/", requireAuth, rateLimit, async (req, res) => {
  try {
    const { candidateProjects } = req.body || {};

    if (
      !Array.isArray(candidateProjects) ||
      candidateProjects.length > MAX_CANDIDATES
    ) {
      return res.status(400).json({
        error: "Invalid recommendation candidates.",
      });
    }

    const userId = req.user.uid;

    const snapshot = await db
      .collection("users")
      .doc(userId)
      .get();

    if (!snapshot.exists) {
      return res.status(404).json({
        error: "Developer profile not found.",
      });
    }

    const user = snapshot.data();

    const developerProfile = {
      skills: Array.isArray(user.skills)
        ? user.skills
        : [],

      level: user.level || "Unknown",
    };

    const result = await getRecommendations({
      userId,
      developerProfile,
      candidateProjects,
    });

    return res.json(result);
  } catch (error) {
    console.error(
      "Recommendation error:",
      error.response?.status ||
      error.code ||
      "unknown"
    );

    return res.status(500).json({
      error: "Failed to get recommendations.",
    });
  }
});

module.exports = router;
