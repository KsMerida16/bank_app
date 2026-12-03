import { ApiError, TransferInput } from "./types";

const ACCOUNT_NUMBER = /^[0-9]{6,20}$/;
const OPERATION_ID = /^[A-Za-z0-9_-]{16,64}$/;
export const MAX_NOTE_LENGTH = 100;
export const MAX_PAGE_SIZE = 50;
export const DEFAULT_PAGE_SIZE = 10;

export function isAccountNumber(value: unknown): value is string {
  return typeof value === "string" && ACCOUNT_NUMBER.test(value);
}

/** Valida el cuerpo de POST /transfers. Las reglas de negocio finales las aplica el servicio Python. */
export function parseTransferBody(body: unknown): TransferInput {
  if (typeof body !== "object" || body === null) {
    throw new ApiError(400, "El cuerpo debe ser un objeto JSON.", "invalid_body");
  }
  const b = body as Record<string, unknown>;

  if (!isAccountNumber(b.fromAccountNumber)) {
    throw new ApiError(400, "fromAccountNumber debe tener entre 6 y 20 dígitos.", "invalid_source");
  }
  if (!isAccountNumber(b.toAccountNumber)) {
    throw new ApiError(400, "toAccountNumber debe tener entre 6 y 20 dígitos.", "invalid_destination");
  }
  if (b.fromAccountNumber === b.toAccountNumber) {
    throw new ApiError(400, "La cuenta de origen y la de destino no pueden ser la misma.", "same_account");
  }
  if (typeof b.amount !== "number" || !Number.isFinite(b.amount) || b.amount <= 0) {
    throw new ApiError(400, "amount debe ser un número mayor que cero.", "invalid_amount");
  }
  if (Math.round(b.amount * 100) / 100 !== b.amount) {
    throw new ApiError(400, "amount admite como máximo 2 decimales.", "amount_decimals");
  }

  const input: TransferInput = {
    fromAccountNumber: b.fromAccountNumber,
    toAccountNumber: b.toAccountNumber,
    amount: b.amount,
  };
  if (b.note !== undefined) {
    if (typeof b.note !== "string" || b.note.length > MAX_NOTE_LENGTH) {
      throw new ApiError(400, `note debe ser texto de máximo ${MAX_NOTE_LENGTH} caracteres.`, "invalid_note");
    }
    input.note = b.note;
  }
  if (b.operationId !== undefined) {
    if (typeof b.operationId !== "string" || !OPERATION_ID.test(b.operationId)) {
      throw new ApiError(400, "operationId debe tener de 16 a 64 caracteres (letras, números, _ o -).", "invalid_operation_id");
    }
    input.operationId = b.operationId;
  }
  return input;
}

export function parsePageSize(raw: unknown): number {
  if (raw === undefined) return DEFAULT_PAGE_SIZE;
  const n = Number(raw);
  if (!Number.isInteger(n) || n < 1 || n > MAX_PAGE_SIZE) {
    throw new ApiError(400, `limit debe ser un entero entre 1 y ${MAX_PAGE_SIZE}.`, "invalid_limit");
  }
  return n;
}

export function parseCursor(raw: unknown): string | null {
  if (raw === undefined || raw === "") return null;
  if (typeof raw !== "string" || raw.length > 40 || !/^[0-9T:.\-]+$/.test(raw)) {
    throw new ApiError(400, "cursor inválido.", "invalid_cursor");
  }
  return raw;
}
