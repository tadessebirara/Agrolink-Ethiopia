import { Prisma } from "../../../generated/prisma/client.js";
import { registerSchema } from "../validation/register.schema.js";
import { registerFarmer } from "../services/register.service.js";
export async function registerController(req, res) {
    // 1. Validate incoming registration data.
    const validation = registerSchema.safeParse(req.body);
    if (!validation.success) {
        res.status(400).json({
            success: false,
            message: "Validation failed",
            errors: validation.error.issues.map((issue) => ({
                field: issue.path.join("."),
                message: issue.message,
            })),
        });
        return;
    }
    try {
        // 2. Execute registration business logic.
        const farmer = await registerFarmer(validation.data);
        // 3. Return successful response.
        res.status(201).json({
            success: true,
            message: "Farmer registered successfully",
            data: {
                user: farmer,
            },
        });
    }
    catch (error) {
        // 4. Handle duplicate email or phone.
        if (error instanceof Prisma.PrismaClientKnownRequestError &&
            error.code === "P2002") {
            res.status(409).json({
                success: false,
                message: "An account with this email or phone already exists",
            });
            return;
        }
        // 5. Handle unexpected errors.
        console.error("Farmer registration failed:", error);
        res.status(500).json({
            success: false,
            message: "Unable to complete registration",
        });
    }
}
