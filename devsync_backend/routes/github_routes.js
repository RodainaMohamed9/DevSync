const express = require("express");

const {
  requireAuth,
} = require("../middleware/auth_middleware");

const {
  discoverProjects,
  GithubServiceError,
} = require("../services/github_service");

const { createRateLimiter } = require("../middleware/rate_limit");
const router = express.Router();
const rateLimit = createRateLimiter({ maxRequests: 5 });

router.post(
  "/discover",
  requireAuth, rateLimit, async (req, res) => {
    try {
      const {
        skills = [],
        limit = 20,
      } = req.body || {};

      if (
        !Array.isArray(skills) ||
        skills.length > 20 ||
        skills.some(
          (skill) =>
            typeof skill !== "string" ||
            skill.length > 50
        ) ||
        !Number.isInteger(limit) ||
        limit < 1 ||
        limit > 30
      ) {
        return res.status(400).json({
          error: "Invalid project discovery parameters.",
        });
      }

      const result = await discoverProjects({
        skills,
        limit,
      });

      return res.json({
        source: "github",
        cached: result.cached,
        count: result.projects.length,
        projects: result.projects,
      });
    } catch (error) {
      if (error instanceof GithubServiceError) {
        return res.status(error.status).json({
          error: error.message,
        });
      }

      console.error(
        "GitHub discovery error:",
        error.code || "unknown"
      );

      return res.status(500).json({
        error: "Unable to discover GitHub projects.",
      });
    }
  }
);

module.exports = router;
