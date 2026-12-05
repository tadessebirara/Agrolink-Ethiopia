import express from "express";
import cors from "cors";
import helmet from "helmet";
import { prisma } from "./database/prisma.js";
const app = express();
import authRouter from "./modules/authentication/routes/auth.routes.js";

// Security headers
app.use(helmet());

// Browser-based frontend access.
// Mobile native applications generally do not use browser CORS.
const allowedOrigin = process.env.WEB_ORIGIN;

app.use(
  cors({
    origin: allowedOrigin
      ? [allowedOrigin]
      : false,
  })
);


// Read JSON request bodies
app.use(express.json({ limit: "1mb" }));

// Health-check endpoint
app.get("/api/v1/health", (_req, res) => {
  res.status(200).json({
    success: true,
    message: "AgroLink API is running",
    data: {
      status: "healthy",
      environment: process.env.NODE_ENV ?? "development",
    },
  });
});

app.get("/api/v1/health/database", async (_req, res) => {
  try {
    await prisma.$queryRaw`SELECT 1`;

    res.status(200).json({
      success: true,
      message: "Database connection is healthy",
      data: {
        database: "connected",
      },
    });
  } catch (error) {
    console.error("Database health check failed:", error);

    res.status(503).json({
      success: false,
      message: "Database is unavailable",
    });
  }
});

export default app;
