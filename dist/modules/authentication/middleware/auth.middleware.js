import { jwtVerify } from "jose";
import { prisma } from "../../../database/prisma.js";
const jwtSecret = process.env.JWT_SECRET;
if (!jwtSecret) {
    throw new Error("JWT_SECRET is not configured");
}
const secretKey = new TextEncoder().encode(jwtSecret);
export async function authenticate(req, res, next) {
    // 1. Read the Authorization header.
    const authorization = req.headers.authorization;
    if (!authorization) {
        res.status(401).json({
            success: false,
            message: "Authentication required",
        });
        return;
    }
    // 2. Extract the Bearer token.
    const parts = authorization.trim().split(/\s+/);
    const scheme = parts[0];
    const token = parts[1];
    if (parts.length !== 2 ||
        !scheme ||
        scheme.toLowerCase() !== "bearer" ||
        !token) {
        res.status(401).json({
            success: false,
            message: "Invalid authorization format",
        });
        return;
    }
    // 3. Verify the token.
    let userId;
    try {
        const { payload } = await jwtVerify(token, secretKey, {
            algorithms: ["HS256"],
            issuer: "agrolink-api",
            audience: "agrolink-users",
        });
        if (!payload.sub) {
            res.status(401).json({
                success: false,
                message: "Invalid access token",
            });
            return;
        }
        userId = payload.sub;
    }
    catch {
        res.status(401).json({
            success: false,
            message: "Invalid or expired access token",
        });
        return;
    }
    // 4. Load the current user from PostgreSQL.
    try {
        const user = await prisma.user.findUnique({
            where: { id: userId },
            select: {
                id: true,
                fullName: true,
                email: true,
                phone: true,
                role: true,
            },
        });
        if (!user) {
            res.status(401).json({
                success: false,
                message: "User account no longer exists",
            });
            return;
        }
        // 5. Attach authenticated user to the response context.
        res.locals.user = user;
        // 6. Continue to the next middleware or controller.
        next();
    }
    catch (error) {
        console.error("Authentication database check failed:", error);
        res.status(500).json({
            success: false,
            message: "Unable to verify authentication",
        });
    }
}
