import { SignJWT } from "jose";

const jwtSecret = process.env.JWT_SECRET;

if (!jwtSecret) {
  throw new Error("JWT_SECRET is not configured");
}

const secretKey = new TextEncoder().encode(jwtSecret);

export async function generateAccessToken(user: {
  id: string;
  role: string;
}): Promise<string> {
  return new SignJWT({
    role: user.role,
  })
    .setProtectedHeader({ alg: "HS256" })
    .setSubject(user.id)
    .setIssuedAt()
    .setExpirationTime("15m")
    .setIssuer("agrolink-api")
    .setAudience("agrolink-users")
    .sign(secretKey);
}
