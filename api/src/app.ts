import express, { NextFunction, Request, Response } from "express";
import { requireAuth } from "./auth";
import {
  ApiError,
  BankData,
  TokenVerifier,
  TransferGateway,
} from "./types";
import {
  isAccountNumber,
  parseCursor,
  parsePageSize,
  parseTransferBody,
} from "./validation";

export interface Dependencies {
  verifier: TokenVerifier;
  data: BankData;
  transfers: TransferGateway;
}

export function createApp({ verifier, data, transfers }: Dependencies) {
  const app = express();
  app.disable("x-powered-by");
  app.use(express.json({ limit: "10kb" }));

  app.use((req, res, next) => {
    res.on("finish", () => {
      if (process.env.NODE_ENV !== "test") {
        console.log(`${req.method} ${req.path} -> ${res.statusCode}`);
      }
    });
    next();
  });

  app.get("/health", (_req, res) => {
    res.json({ status: "ok" });
  });

  const auth = requireAuth(verifier);

  app.get("/accounts", auth, async (req, res, next) => {
    try {
      res.json({ items: await data.accountsOf(req.user!.uid) });
    } catch (err) {
      next(err);
    }
  });

  app.get("/accounts/:number/movements", auth, async (req, res, next) => {
    try {
      const number = req.params.number;
      if (!isAccountNumber(number)) {
        throw new ApiError(400, "Número de cuenta inválido.", "invalid_account");
      }
      const limit = parsePageSize(req.query.limit);
      const cursor = parseCursor(req.query.cursor);
      const uid = req.user!.uid;
      if (!(await data.ownsAccount(uid, number))) {
        throw new ApiError(404, "La cuenta no existe.", "account_not_found");
      }
      res.json(await data.movementsOf(uid, number, limit, cursor));
    } catch (err) {
      next(err);
    }
  });

  app.post("/transfers", auth, async (req, res, next) => {
    try {
      const input = parseTransferBody(req.body);
      const uid = req.user!.uid;
      if (!(await data.ownsAccount(uid, input.fromAccountNumber))) {
        throw new ApiError(403, "La cuenta de origen no es tuya.", "not_owner");
      }
      res.status(201).json(await transfers.transfer(req.user!, input));
    } catch (err) {
      next(err);
    }
  });

  app.use((_req, _res, next) => {
    next(new ApiError(404, "Ruta no encontrada.", "not_found"));
  });

  app.use((err: unknown, _req: Request, res: Response, _next: NextFunction) => {
    if (err instanceof ApiError) {
      res.status(err.status).json({ error: { message: err.message, reason: err.reason } });
      return;
    }
    if (err instanceof SyntaxError) {
      res.status(400).json({ error: { message: "JSON inválido.", reason: "invalid_json" } });
      return;
    }
    console.error("Error no controlado:", err instanceof Error ? err.message : err);
    res.status(500).json({ error: { message: "Error interno.", reason: "internal" } });
  });

  return app;
}
