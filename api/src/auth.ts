import { NextFunction, Request, Response } from "express";
import { ApiError, AuthUser, TokenVerifier } from "./types";

declare module "express-serve-static-core" {
  interface Request {
    user?: AuthUser;
  }
}

export function requireAuth(verifier: TokenVerifier) {
  return async (req: Request, _res: Response, next: NextFunction) => {
    const header = req.header("authorization") ?? "";
    const match = /^Bearer\s+(\S+)$/i.exec(header);
    if (!match || !match[1]) {
      return next(new ApiError(401, "Falta el token (Authorization: Bearer ...).", "missing_token"));
    }
    try {
      const uid = await verifier.verify(match[1]);
      req.user = { uid, token: match[1] };
      next();
    } catch {
      next(new ApiError(401, "Token inválido o vencido.", "invalid_token"));
    }
  };
}
