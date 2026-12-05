import express from "express";
import cors from "cors";
import helmet from "helmet";
import { prisma } from "./database/prisma.js";
import authRouter from "./modules/authentication/routes/auth.routes.js";
const app = express();
// Environment configuration
const allowedOrigin = process.env.WEB_ORIGIN;
// 1. Security headers
app.use(helmet());
// 2. CORS configuration
app.use(cors({
    origin: allowedOrigin ? [allowedOrigin] : false,
}));
// 3. Parse incoming JSON request bodies
// This must come before API routes.
app.use(express.json({ limit: "1mb" }));
// 4. Authentication routes
app.use("/api/v1/auth", authRouter);
// 5. General health check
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
// 6. Database health check
app.get("/api/v1/health/database", async (_req, res) => {
    try {
        await prisma.$queryRaw `SELECT 1`;
        res.status(200).json({
            success: true,
            message: "Database connection is healthy",
            data: {
                database: "connected",
            },
        });
    }
    catch (error) {
        console.error("Database health check failed:", error);
        res.status(503).json({
            success: false,
            message: "Database is unavailable",
        });
    }
});
export default app;
