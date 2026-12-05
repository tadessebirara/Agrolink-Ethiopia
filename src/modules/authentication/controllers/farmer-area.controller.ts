import type { Request, Response } from "express";

export function farmerAreaController(
  _req: Request,
  res: Response,
): void {
  res.status(200).json({
    success: true,
    message: "Welcome to the farmer area",
    data: {
      access: "FARMER",
      user: res.locals.user,
    },
  });
}
