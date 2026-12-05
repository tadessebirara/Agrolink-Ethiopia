import { Router } from "express";

import { registerController } from "../controllers/register.controller.js";
import { loginController } from "../controllers/login.controller.js";
import { meController } from "../controllers/me.controller.js";
import { farmerAreaController } from "../controllers/farmer-area.controller.js";

import { authenticate } from "../middleware/auth.middleware.js";
import { authorize } from "../middleware/authorize.middleware.js";

import {
  loginRateLimiter,
  registerRateLimiter,
} from "../middleware/auth-rate-limit.middleware.js";

const authRouter = Router();

// Public routes with rate limiting
authRouter.post("/register", registerRateLimiter, registerController);

authRouter.post("/login", loginRateLimiter, loginController);

// Protected routes
authRouter.get("/me", authenticate, meController);

authRouter.get(
  "/farmer-area",
  authenticate,
  authorize("FARMER"),
  farmerAreaController,
);

export default authRouter;
