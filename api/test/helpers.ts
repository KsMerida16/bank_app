import { createApp } from "../src/app";
import {
  Account,
  ApiError,
  AuthUser,
  BankData,
  MovementsPage,
  TokenVerifier,
  TransferGateway,
  TransferInput,
  TransferResult,
} from "../src/types";

export const TOKEN_ANA = "token-de-ana";
export const TOKEN_LUIS = "token-de-luis";

export class FakeVerifier implements TokenVerifier {
  async verify(token: string): Promise<string> {
    if (token === TOKEN_ANA) return "uid-ana";
    if (token === TOKEN_LUIS) return "uid-luis";
    throw new Error("inválido");
  }
}

export const ANA_ACCOUNTS: Account[] = [
  { number: "1000001111", type: "Ahorro", currency: "GTQ", name: "Ahorro Ana", balance: 1000 },
  { number: "2000002222", type: "Monetaria", currency: "GTQ", name: "Monetaria Ana", balance: 500 },
];

export class FakeData implements BankData {
  movementCalls: Array<[string, string, number, string | null]> = [];

  async accountsOf(uid: string): Promise<Account[]> {
    return uid === "uid-ana" ? ANA_ACCOUNTS : [];
  }
  async ownsAccount(uid: string, number: string): Promise<boolean> {
    return (await this.accountsOf(uid)).some((a) => a.number === number);
  }
  async movementsOf(uid: string, number: string, limit: number, cursor: string | null): Promise<MovementsPage> {
    this.movementCalls.push([uid, number, limit, cursor]);
    return {
      items: [
        {
          date: "2026-12-01",
          timestamp: "2026-12-01T10:00:00.000000",
          description: "Pago",
          amount: 10,
          type: "Débito",
          sign: "-",
          category: "Transfer",
        },
      ],
      nextCursor: null,
    };
  }
}

export class FakeTransfers implements TransferGateway {
  calls: Array<{ user: AuthUser; input: TransferInput }> = [];
  failWith: ApiError | null = null;

  async transfer(user: AuthUser, input: TransferInput): Promise<TransferResult> {
    this.calls.push({ user, input });
    if (this.failWith) throw this.failWith;
    return { ok: true, newBalance: 840, reference: "ref1", fee: 0 };
  }
}

export function buildApp() {
  const data = new FakeData();
  const transfers = new FakeTransfers();
  const app = createApp({ verifier: new FakeVerifier(), data, transfers });
  return { app, data, transfers };
}
