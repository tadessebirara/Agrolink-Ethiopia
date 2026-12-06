
import { z } from "zod";

export const updateProfileSchema = z
  .object({
    fullName: z
      .string()
      .trim()
      .min(2, "Full name must contain at least 2 characters")
      .max(100, "Full name cannot exceed 100 characters")
      .optional(),

    phone: z
      .string()
      .trim()
      .min(7, "Phone number must contain at least 7 characters")
      .max(20, "Phone number cannot exceed 20 characters")
      .nullable()
      .optional(),
  })
  .strict()
  .refine(
    (data) =>
      data.fullName !== undefined ||
      data.phone !== undefined,
    {
      message: "Provide at least one profile field to update",
    },
  );

export type UpdateProfileInput = z.infer<
  typeof updateProfileSchema
>;
