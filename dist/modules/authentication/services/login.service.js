import argon2 from "argon2";
import { prisma } from "../../../database/prisma.js";
export async function loginUser(input) {
    // 1. Find the account using its email.
    const user = await prisma.user.findUnique({
        where: {
            email: input.email,
        },
    });
    // 2. Reject unknown email addresses.
    if (!user) {
        return null;
    }
    // 3. Verify the submitted password against the stored hash.
    const passwordIsValid = await argon2.verify(user.password, input.password);
    if (!passwordIsValid) {
        return null;
    }
    // 4. Return only safe user information.
    return {
        id: user.id,
        fullName: user.fullName,
        email: user.email,
        phone: user.phone,
        role: user.role,
    };
}
