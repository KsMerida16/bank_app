/** Cuenta tal como se guarda en Firestore (colección `accounts`). */
export interface Account {
  number: string;
  type: string;
  currency: string;
  name: string;
  balance: number;
}

/** Movimiento (colección `movs`). */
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
  /** Cursor para la siguiente página (timestamp del último movimiento). */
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

/** Usuario autenticado que deja el middleware JWT. */
export interface AuthUser {
  uid: string;
  /** El mismo token, para reenviarlo a la Cloud Function. */
  token: string;
}

export interface TokenVerifier {
  /** Devuelve el uid si el JWT es válido; lanza si no lo es. */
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

/** Error de negocio con el código HTTP que debe recibir el cliente. */
export class ApiError extends Error {
  constructor(
    public readonly status: number,
    message: string,
    public readonly reason?: string,
  ) {
    super(message);
  }
}
