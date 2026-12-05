import type { Request, Response } from "express";

export function meController(_req: Request, res: Response): void {
  const user = res.locals.user;

  res.status(200).json({
    success: true,
    message: "Authenticated user retrieved successfully",
    data: {
      user,
    },
  });
}
