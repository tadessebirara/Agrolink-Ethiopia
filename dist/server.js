import "dotenv/config";
import app from "./app.js";
import { prisma } from "./database/prisma.js";
const PORT = Number(process.env.PORT) || 5000;
async function startServer() {
    try {
        // Connect to PostgreSQL before accepting requests.
        await prisma.$connect();
        console.log("AgroLink database connected successfully");
        const server = app.listen(PORT, () => {
            console.log(`AgroLink API running at http://localhost:${PORT}`);
        });
        // Gracefully close the server and database connection.
        const shutdown = () => {
            console.log("Shutting down AgroLink API...");
            server.close(async () => {
                await prisma.$disconnect();
                console.log("Database connection closed");
                process.exit(0);
            });
        };
        process.on("SIGINT", shutdown);
        process.on("SIGTERM", shutdown);
    }
    catch (error) {
        console.error("Failed to start AgroLink API:", error);
        await prisma.$disconnect();
        process.exit(1);
    }
}
startServer();
