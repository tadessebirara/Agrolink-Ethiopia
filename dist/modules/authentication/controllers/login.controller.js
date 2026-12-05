import { loginSchema } from "../validation/login.schema.js";
import { loginUser } from "../services/login.service.js";
import { generateAccessToken } from "../services/token.service.js";
export async function loginController(req, res) {
    // 1. Validate incoming data.
    const validation = loginSchema.safeParse(req.body);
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
        // 2. Verify user credentials.
        const user = await loginUser(validation.data);
        if (!user) {
            res.status(401).json({
                success: false,
                message: "Invalid email or password",
            });
            return;
        }
        // 3. Generate access token.
        const accessToken = await generateAccessToken(user);
        // 4. Return token and safe user information.
        res.status(200).json({
            success: true,
            message: "Login successful",
            data: {
                accessToken,
                tokenType: "Bearer",
                expiresIn: 900,
                user,
            },
        });
    }
    catch (error) {
        console.error("Login failed:", error);
        res.status(500).json({
            success: false,
            message: "Unable to complete login",
        });
    }
}
