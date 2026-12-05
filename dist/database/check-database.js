import "dotenv/config";
import { prisma } from "./prisma.js";
async function checkDatabase() {
    try {
        await prisma.$connect();
        await prisma.$queryRaw `SELECT 1`;
        console.log("AgroLink database connected successfully");
    }
    catch (error) {
        console.error("Database connection failed:", error);
        process.exitCode = 1;
    }
    finally {
        await prisma.$disconnect();
    }
}
checkDatabase();
