
require("dotenv").config();

const express = require("express");
const cors = require("cors");

const notificationRoutes = require(
  "./routes/notification_routes"
);

const recommendationRoutes = require(
  "./routes/recommendation_routes"
);

const githubRoutes = require(
  "./routes/github_routes"
);
const requestRoutes = require("./routes/request_routes");

const app = express();

app.disable("x-powered-by");

app.use(cors());

app.use(
  express.json({
    limit: "256kb",
  })
);
app.use("/api/requests", requestRoutes);

// ========================================
// HEALTH CHECK
// ========================================

app.get("/health", (req, res) => {
  res.json({
    status: "ok",
    service: "DevSync Backend",
  });
});

// ========================================
// API ROUTES
// ========================================

app.use(
  "/api/notifications",
  notificationRoutes
);

app.use(
  "/api/recommend",
  recommendationRoutes
);

app.use(
  "/api/github",
  githubRoutes
);

// ========================================
// NOT FOUND
// ========================================

app.use((req, res) => {
  res.status(404).json({
    error: "Route not found.",
  });
});

// ========================================
// ERROR HANDLER
// ========================================

app.use((error, req, res, next) => {
  console.error(
    "Server error:",
    error.code || "unknown"
  );

  const status = [400, 413, 415].includes(
    error.status
  )
    ? error.status
    : 500;

  res.status(status).json({
    error: "Unable to process request.",
  });
});

// ========================================
// START SERVER
// ========================================

const PORT = Number(
  process.env.PORT || 3000
);

app.listen(PORT, "0.0.0.0", () => {
  console.log(
    `DevSync Backend running on port ${PORT}`
  );
});
