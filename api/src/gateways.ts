import { App, getApps, initializeApp } from "firebase-admin/app";
import { getAuth } from "firebase-admin/auth";
import { getFirestore } from "firebase-admin/firestore";
import {
  Account,
  ApiError,
  AuthUser,
  BankData,
  Movement,
  MovementsPage,
  TokenVerifier,
  TransferGateway,
  TransferInput,
  TransferResult,
} from "./types";

function firebaseApp(): App {
  return getApps()[0] ?? initializeApp({ projectId: process.env.GCLOUD_PROJECT });
}

/** Verifica el JWT (ID token de Firebase). Con FIREBASE_AUTH_EMULATOR_HOST usa el emulador. */
export class FirebaseTokenVerifier implements TokenVerifier {
  async verify(token: string): Promise<string> {
    const decoded = await getAuth(firebaseApp()).verifyIdToken(token);
    return decoded.uid;
  }
}

/** Lectura de cuentas y movimientos en Firestore (solo lectura). */
export class FirestoreBankData implements BankData {
  private get db() {
    return getFirestore(firebaseApp());
  }

  async accountsOf(uid: string): Promise<Account[]> {
    const snap = await this.db.collection("accounts").where("user_id", "==", uid).get();
    return snap.docs.map((doc) => {
      const d = doc.data();
      return {
        number: String(d.number),
        type: String(d.type ?? ""),
        currency: String(d.currency ?? ""),
        name: String(d.name ?? ""),
        balance: Number(d.balance ?? 0),
      };
    });
  }

  async ownsAccount(uid: string, number: string): Promise<boolean> {
    const snap = await this.db
      .collection("accounts")
      .where("user_id", "==", uid)
      .where("number", "==", number)
      .limit(1)
      .get();
    return !snap.empty;
  }

  async movementsOf(
    uid: string,
    accountNumber: string,
    limit: number,
    cursor: string | null,
  ): Promise<MovementsPage> {
    let query = this.db
      .collection("movs")
      .where("user_id", "==", uid)
      .where("product_id", "==", accountNumber)
      .orderBy("timestamp", "desc");
    if (cursor) query = query.startAfter(cursor);
    const snap = await query.limit(limit).get();
    const items: Movement[] = snap.docs.map((doc) => {
      const d = doc.data();
      return {
        date: String(d.date ?? ""),
        timestamp: String(d.timestamp ?? ""),
        description: String(d.description ?? ""),
        amount: Number(d.amount ?? 0),
        type: String(d.type ?? ""),
        sign: String(d.sign ?? ""),
        category: String(d.category ?? ""),
      };
    });
    const last = items[items.length - 1];
    return { items, nextCursor: items.length === limit && last ? last.timestamp : null };
  }
}

const STATUS_BY_CODE: Record<string, number> = {
  UNAUTHENTICATED: 401,
  PERMISSION_DENIED: 403,
  NOT_FOUND: 404,
  INVALID_ARGUMENT: 400,
  FAILED_PRECONDITION: 400,
  ALREADY_EXISTS: 409,
};

type Fetcher = typeof fetch;

/**
 * Ejecuta la transferencia llamando a la Cloud Function `transfer_funds` (Python),
 * que concentra las reglas de negocio, las comisiones y la idempotencia.
 * Esta API NO duplica esas reglas: solo valida el formato y reenvía el JWT.
 * Protocolo "callable": POST {data: ...} con `Authorization: Bearer <JWT>`.
 */
export class CloudFunctionTransferGateway implements TransferGateway {
  constructor(
    private readonly url: string,
    private readonly fetcher: Fetcher = fetch,
  ) {}

  async transfer(user: AuthUser, input: TransferInput): Promise<TransferResult> {
    let response: Response;
    try {
      response = await this.fetcher(this.url, {
        method: "POST",
        headers: {
          "content-type": "application/json",
          authorization: `Bearer ${user.token}`,
        },
        body: JSON.stringify({ data: input }),
        signal: AbortSignal.timeout(30_000),
      });
    } catch {
      throw new ApiError(502, "El servicio de transferencias no responde.", "upstream_unavailable");
    }

    const payload = (await response.json().catch(() => ({}))) as {
      result?: TransferResult;
      error?: { status?: string; message?: string; details?: { reason?: string } };
    };

    if (response.ok && payload.result) return payload.result;

    const status = payload.error?.status ?? "";
    throw new ApiError(
      STATUS_BY_CODE[status] ?? 502,
      payload.error?.message ?? "No se pudo completar la transferencia.",
      payload.error?.details?.reason,
    );
  }
}

export function functionsUrl(env: NodeJS.ProcessEnv = process.env): string {
  const base = env.FUNCTIONS_BASE_URL ?? "";
  const project = env.GCLOUD_PROJECT ?? "bankpick-dev";
  const region = env.FUNCTIONS_REGION ?? "us-central1";
  if (!base) {
    return `https://${region}-${project}.cloudfunctions.net/transfer_funds`;
  }
  return `${base.replace(/\/$/, "")}/${project}/${region}/transfer_funds`;
}
