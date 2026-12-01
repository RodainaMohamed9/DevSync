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

const requestRoutes = require(
  "./routes/request_routes"
);

const app = express();

app.disable("x-powered-by");

app.use(cors());

app.use(
  express.json({
    limit: "256kb",
  })
);

// ========================================
// HEALTH CHECK
// ========================================

app.get("/health", (req, res) => {
  res.status(200).json({
    status: "ok",
    service: "DevSync Backend",
  });
});

// ========================================
// API ROUTES
// ========================================

app.use(
  "/api/requests",
  requestRoutes
);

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

app.use("/api/growth", require("./routes/growth_routes"));
app.use("/api/project-workspaces", require("./routes/project_workspace_routes"));
app.use("/api/profile", require("./routes/profile_routes"));

app.use((req, res) => {
  res.status(404).json({
    error: "Route not found.",
  });
});

// ========================================
// ERROR HANDLER
// ========================================

app.use((error, req, res, next) => {
  if (res.headersSent) {
    return next(error);
  }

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

if (
  !Number.isInteger(PORT) ||
  PORT < 1 ||
  PORT > 65535
) {
  throw new Error("Invalid server port.");
}

const server = app.listen(
  PORT,
  "0.0.0.0"
);

server.on("listening", () => {
  console.log(
    `DevSync Backend running on port ${PORT}`
  );
});

server.on("error", (error) => {
  console.error(
    "Server startup failed:",
    error.code || "unknown"
  );

  process.exit(1);
});

// ========================================
// GRACEFUL SHUTDOWN
// ========================================

function shutdown(signal) {
  console.log(
    `${signal} received. Shutting down server.`
  );

  const timeout = setTimeout(() => {
    process.exit(1);
  }, 10000);

  timeout.unref();

  server.close((error) => {
    clearTimeout(timeout);

    process.exit(error ? 1 : 0);
  });
}

process.once("SIGTERM", () => {
  shutdown("SIGTERM");
});

process.once("SIGINT", () => {
  shutdown("SIGINT");
});