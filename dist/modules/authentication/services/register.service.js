import argon2 from "argon2";
import { prisma } from "../../../database/prisma.js";
export async function registerFarmer(input) {
    // 1. Hash the password before saving it.
    const passwordHash = await argon2.hash(input.password, {
        type: argon2.argon2id,
    });
    // 2. Save the farmer in PostgreSQL.
    const farmer = await prisma.user.create({
        data: {
            fullName: input.fullName,
            email: input.email,
            phone: input.phone || null,
            password: passwordHash,
            // Never accept a privileged role from public registration.
            role: "FARMER",
        },
        // 3. Return only safe user information.
        select: {
            id: true,
            fullName: true,
            email: true,
            phone: true,
            role: true,
            createdAt: true,
        },
    });
    return farmer;
}
