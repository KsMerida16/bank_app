from __future__ import annotations

from datetime import datetime, timedelta, timezone
from decimal import ROUND_HALF_UP, Decimal, InvalidOperation
from typing import Any, Mapping

MAX_TRANSFER_AMOUNT = Decimal("50000.00")
MAX_NOTE_LENGTH = 100
CENT = Decimal("0.01")

# Comisión por transferir a terceros: 1 % con mínimo y máximo, solo desde el
# umbral. Entre cuentas del mismo cliente no se cobra.
FEE_THRESHOLD = Decimal("500.00")
FEE_RATE = Decimal("0.01")
MIN_FEE = Decimal("5.00")
MAX_FEE = Decimal("50.00")

# Guatemala no usa horario de verano: UTC-6 fijo todo el año.
GT_TZ = timezone(timedelta(hours=-6))


class TransferError(Exception):
    """Error de negocio. `code` equivale al código de `HttpsError`."""

    def __init__(self, code: str, message: str) -> None:
        super().__init__(message)
        self.code = code
        self.message = message


def parse_amount(raw: Any) -> Decimal:
    """Convierte el monto recibido y valida que sea un importe razonable."""
    if raw is None or isinstance(raw, bool):
        raise TransferError("invalid-argument", "El monto es obligatorio.")
    try:
        value = Decimal(str(raw))
    except (InvalidOperation, ValueError):
        raise TransferError("invalid-argument", "El monto no es válido.") from None
    if not value.is_finite():
        raise TransferError("invalid-argument", "El monto no es válido.")
    if value <= 0:
        raise TransferError("invalid-argument", "El monto debe ser mayor que cero.")
    if value != value.quantize(CENT, rounding=ROUND_HALF_UP):
        raise TransferError(
            "invalid-argument", "El monto admite como máximo 2 decimales."
        )
    if value > MAX_TRANSFER_AMOUNT:
        raise TransferError(
            "invalid-argument",
            f"El monto máximo por transferencia es Q {MAX_TRANSFER_AMOUNT:,.2f}.",
        )
    return value.quantize(CENT)


def clean_note(raw: Any) -> str:
    """Normaliza la nota opcional (texto plano, longitud limitada)."""
    if raw is None:
        return ""
    if not isinstance(raw, str):
        raise TransferError("invalid-argument", "La nota no es válida.")
    return " ".join(raw.split())[:MAX_NOTE_LENGTH]


def calculate_fee(
    source: Mapping[str, Any], dest: Mapping[str, Any], amount: Decimal
) -> Decimal:
    if source.get("user_id") == dest.get("user_id"):
        return Decimal("0.00")
    if amount < FEE_THRESHOLD:
        return Decimal("0.00")
    fee = (amount * FEE_RATE).quantize(CENT, rounding=ROUND_HALF_UP)
    return min(max(fee, MIN_FEE), MAX_FEE)


def validate_transfer(
    *,
    uid: str,
    source_id: str,
    source: Mapping[str, Any] | None,
    dest_id: str,
    dest: Mapping[str, Any] | None,
    amount: Decimal,
    fee: Decimal = Decimal("0.00"),
) -> None:
    """Valida la transferencia. Lanza `TransferError` si no se puede hacer."""
    if source is None:
        raise TransferError("not-found", "La cuenta de origen no existe.")
    if dest is None:
        raise TransferError("not-found", "La cuenta de destino no existe.")
    if source.get("user_id") != uid:
        raise TransferError(
            "permission-denied", "La cuenta de origen no te pertenece."
        )
    if source_id == dest_id:
        raise TransferError(
            "invalid-argument", "La cuenta de origen y destino son la misma."
        )
    if source.get("currency") != dest.get("currency"):
        raise TransferError(
            "failed-precondition", "Las cuentas deben tener la misma moneda."
        )
    if _balance(source) < amount + fee:
        raise TransferError(
            "failed-precondition",
            "Saldo insuficiente (el monto más la comisión supera tu saldo).",
        )


def apply_transfer(
    source: Mapping[str, Any],
    dest: Mapping[str, Any],
    amount: Decimal,
    fee: Decimal = Decimal("0.00"),
) -> tuple[float, float]:
    return float(_balance(source) - amount - fee), float(_balance(dest) + amount)


def build_movements(
    *,
    now: datetime,
    amount: Decimal,
    source: Mapping[str, Any],
    dest: Mapping[str, Any],
    note: str = "",
) -> tuple[dict[str, Any], dict[str, Any]]:
    """Arma los movimientos (débito del origen, crédito del destino).

    Mismo formato que usa la app: `date` YYYY-MM-DD y `timestamp` ordenable
    como texto. El timestamp debe ser único por usuario (es el cursor de la
    paginación), por eso el crédito se desfasa 1 microsegundo: así no choca
    si ambas cuentas son del mismo usuario.
    """
    debit_time = now.astimezone(GT_TZ)
    credit_time = debit_time + timedelta(microseconds=1)
    suffix = f" · {note}" if note else ""
    value = float(amount)

    debit = {
        "user_id": source["user_id"],
        "product_id": source.get("number"),
        "date": debit_time.strftime("%Y-%m-%d"),
        "timestamp": debit_time.strftime("%Y-%m-%dT%H:%M:%S.%f"),
        "description": f"Transferencia a cuenta {_mask(dest.get('number'))}{suffix}",
        "amount": value,
        "type": "Débito",
        "sign": "-",
        "category": "Transfer",
    }
    credit = {
        "user_id": dest["user_id"],
        "product_id": dest.get("number"),
        "date": credit_time.strftime("%Y-%m-%d"),
        "timestamp": credit_time.strftime("%Y-%m-%dT%H:%M:%S.%f"),
        "description": (
            f"Transferencia de cuenta {_mask(source.get('number'))}{suffix}"
        ),
        "amount": value,
        "type": "Crédito",
        "sign": "+",
        "category": "Transfer",
    }
    return debit, credit


def build_fee_movement(
    *, now: datetime, fee: Decimal, source: Mapping[str, Any]
) -> dict[str, Any] | None:
    if fee <= 0:
        return None
    fee_time = now.astimezone(GT_TZ) + timedelta(microseconds=2)
    return {
        "user_id": source["user_id"],
        "product_id": source.get("number"),
        "date": fee_time.strftime("%Y-%m-%d"),
        "timestamp": fee_time.strftime("%Y-%m-%dT%H:%M:%S.%f"),
        "description": "Comisión por transferencia",
        "amount": float(fee),
        "type": "Débito",
        "sign": "-",
        "category": "Fee",
    }


def _balance(account: Mapping[str, Any]) -> Decimal:
    return Decimal(str(account.get("balance", 0)))


def _mask(number: Any) -> str:
    text = str(number or "")
    return f"****{text[-4:]}" if text else "****"
