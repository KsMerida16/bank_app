export interface Account {
  number: string;
  type: string;
  currency: string;
  name: string;
  balance: number;
}

export interface Movement {
  date: string;
  timestamp: string;
  description: string;
  amount: number;
  type: string;
  sign: string;
  category: string;
}

export interface MovementsPage {
  items: Movement[];
  nextCursor: string | null;
}

export interface TransferInput {
  fromAccountNumber: string;
  toAccountNumber: string;
  amount: number;
  note?: string;
  operationId?: string;
}

export interface TransferResult {
  ok: boolean;
  newBalance: number;
  reference: string;
  fee: number;
  duplicate?: boolean;
}

export interface AuthUser {
  uid: string;
  token: string;
}

export interface TokenVerifier {
  verify(token: string): Promise<string>;
}

export interface BankData {
  accountsOf(uid: string): Promise<Account[]>;
  ownsAccount(uid: string, number: string): Promise<boolean>;
  movementsOf(
    uid: string,
    accountNumber: string,
    limit: number,
    cursor: string | null,
  ): Promise<MovementsPage>;
}

export interface TransferGateway {
  transfer(user: AuthUser, input: TransferInput): Promise<TransferResult>;
}

export class ApiError extends Error {
  constructor(
    public readonly status: number,
    message: string,
    public readonly reason?: string,
  ) {
    super(message);
  }
}
