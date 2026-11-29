const express = require("express");
const { requireAuth } = require("../middleware/auth_middleware");
const { createRateLimiter } = require("../middleware/rate_limit");
const { db } = require("../config/firebase_admin");
const { goals, generateGrowth } = require("../services/growth_service");
const router = express.Router();
const limit = createRateLimiter({ maxRequests: 2 });
router.post("/", requireAuth, limit, async (req, res) => {
  const goal = req.body?.goal;
  if (!goals.includes(goal)) return res.status(400).json({error: "Select a valid learning goal."});
  try {
    const snapshot = await db.collection("users").doc(req.user.uid).get();
    if (!snapshot.exists) return res.status(404).json({error: "Developer profile not found."});
    const user = snapshot.data();
    const skills = Array.isArray(user.skills) ? user.skills.filter(s => typeof s === "string" && s.trim()).slice(0, 30).map(s => s.trim().slice(0, 80)) : [];
    if (!skills.length) return res.status(400).json({error: "Add skills to your profile first."});
    const level = ["Beginner", "Intermediate", "Advanced"].includes(user.level) ? user.level : "Unknown";
    const plan = await generateGrowth({skills, level}, goal);
    return res.json({source: "gemini", goal, ...plan});
  } catch (error) {
    console.error("Growth generation failed:", {
  status: error.response?.status ?? null,
  code: error.code ?? null,
  providerStatus: error.response?.data?.error?.status ?? null,
  message: error.response?.data?.error?.message
    ?? error.message
    ?? "Unknown error"
});
    return res.status(503).json({error: "Growth advisor is temporarily unavailable. Please try again later."});
  }
});
module.exports = router;
