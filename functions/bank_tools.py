"""Herramientas del asistente (estilo MCP): nombre, descripción y esquema JSON.

El modelo de lenguaje solo puede usar estas herramientas. Ninguna mueve dinero:
`prepare_transfer` valida y devuelve una *propuesta* que el usuario debe
confirmar con un botón en la app; la transferencia real la hace después
`transfer_funds`, con todas sus reglas y la idempotencia.

Privacidad: el modelo nunca recibe números de cuenta completos. Las cuentas
propias se nombran con referencias (`A1`, `A2`...) y las ajenas se muestran
enmascaradas (`***1112`). Los números completos viajan solo en la propuesta,
directo del servidor a la app.
"""

from __future__ import annotations

import re
from dataclasses import dataclass
from decimal import Decimal
from typing import Any, Protocol

import transfer_rules as rules

# Límite propio del asistente (mismo que el asistente guiado): montos mayores
# se derivan a una persona o al formulario.
ASSISTANT_MAX_AMOUNT = Decimal("5000.00")
_ACCOUNT_NUMBER = re.compile(r"^[0-9]{6,20}$")


class BankData(Protocol):
    """Acceso a datos que necesitan las herramientas (Firestore o un doble)."""

    def accounts_of(self, uid: str) -> list[dict[str, Any]]: ...

    def favorites_of(self, uid: str) -> list[dict[str, Any]]: ...

    def account_by_number(self, number: str) -> dict[str, Any] | None: ...


@dataclass
class ToolOutcome:
    """`result` es lo único que ve el modelo; `proposal` va solo a la app."""

    result: dict[str, Any]
    proposal: dict[str, Any] | None = None


def mask(number: str) -> str:
    return f"***{str(number)[-4:]}"


_TRANSFER_PROPS = {
    "from_account": {
        "type": "string",
        "description": "Referencia de la cuenta propia de origen (A1, A2...).",
    },
    "to": {
        "type": "string",
        "description": (
            "Alias de una cuenta favorita o número de cuenta (solo dígitos) "
            "que el usuario dijo."
        ),
    },
    "amount": {"type": "number", "description": "Monto en quetzales."},
}

TOOL_SCHEMAS: list[dict[str, Any]] = [
    {
        "name": "get_balances",
        "description": "Lista las cuentas del usuario con su saldo y su referencia.",
        "input_schema": {"type": "object", "properties": {}},
    },
    {
        "name": "list_favorites",
        "description": "Lista las cuentas favoritas del usuario (alias y cuenta enmascarada).",
        "input_schema": {"type": "object", "properties": {}},
    },
    {
        "name": "quote_fee",
        "description": (
            "Calcula la comisión de una transferencia sin hacerla. "
            "Úsala cuando pregunten cuánto costaría."
        ),
        "input_schema": {
            "type": "object",
            "properties": _TRANSFER_PROPS,
            "required": ["from_account", "to", "amount"],
        },
    },
    {
        "name": "prepare_transfer",
        "description": (
            "Prepara una transferencia para que el usuario la confirme con un "
            "botón. NO mueve dinero. Úsala solo cuando el usuario pida enviar "
            "dinero y haya dado destino y monto."
        ),
        "input_schema": {
            "type": "object",
            "properties": _TRANSFER_PROPS,
            "required": ["from_account", "to", "amount"],
        },
    },
]


class BankTools:
    def __init__(self, uid: str, data: BankData) -> None:
        self._uid = uid
        self._data = data
        accounts = sorted(data.accounts_of(uid), key=lambda a: str(a.get("number")))
        self._refs = {f"A{i + 1}": a for i, a in enumerate(accounts)}

    def schemas(self) -> list[dict[str, Any]]:
        return TOOL_SCHEMAS

    def call(self, name: str, args: dict[str, Any]) -> ToolOutcome:
        if not isinstance(args, dict):
            args = {}
        handlers = {
            "get_balances": self._get_balances,
            "list_favorites": self._list_favorites,
            "quote_fee": self._quote_fee,
            "prepare_transfer": self._prepare_transfer,
        }
        handler = handlers.get(name)
        if handler is None:
            return ToolOutcome({"error": "unknown_tool"})
        try:
            return handler(args)
        except rules.TransferError as err:
            return ToolOutcome({"error": err.reason or err.code, "message": err.message})

    # ── lectura ──────────────────────────────────────────────────────────────

    def _get_balances(self, _: dict[str, Any]) -> ToolOutcome:
        return ToolOutcome(
            {
                "accounts": [
                    {
                        "ref": ref,
                        "type": a.get("type"),
                        "masked": mask(a.get("number", "")),
                        "balance": float(a.get("balance", 0)),
                        "currency": a.get("currency", "GTQ"),
                    }
                    for ref, a in self._refs.items()
                ]
            }
        )

    def _list_favorites(self, _: dict[str, Any]) -> ToolOutcome:
        return ToolOutcome(
            {
                "favorites": [
                    {
                        "alias": str(f.get("alias", ""))[:40],
                        "masked": mask(f.get("account_number", "")),
                    }
                    for f in self._data.favorites_of(self._uid)
                ]
            }
        )

    # ── transferencias (solo cálculo / propuesta) ────────────────────────────

    def _resolve(self, args: dict[str, Any]):
        source = self._refs.get(str(args.get("from_account", "")).strip().upper())
        if source is None:
            raise rules.TransferError(
                "not-found", "La cuenta de origen no existe.", "source_not_found"
            )
        amount = rules.parse_amount(args.get("amount"))
        dest_number = self._destination_number(str(args.get("to", "")).strip())
        dest = self._data.account_by_number(dest_number)
        if dest is None:
            raise rules.TransferError(
                "not-found", "La cuenta de destino no existe.", "dest_not_found"
            )
        fee = rules.calculate_fee(source, dest, amount)
        rules.validate_transfer(
            uid=self._uid,
            source_id=source["id"],
            source=source,
            dest_id=dest["id"],
            dest=dest,
            amount=amount,
            fee=fee,
        )
        return source, dest_number, dest, amount, fee

    def _destination_number(self, raw: str) -> str:
        for f in self._data.favorites_of(self._uid):
            if str(f.get("alias", "")).strip().lower() == raw.lower() and raw:
                return str(f["account_number"])
        if _ACCOUNT_NUMBER.fullmatch(raw):
            return raw
        raise rules.TransferError(
            "invalid-argument", "No reconozco ese destino.", "destination_unknown"
        )

    def _quote_fee(self, args: dict[str, Any]) -> ToolOutcome:
        _, _, _, amount, fee = self._resolve(args)
        return ToolOutcome(
            {"fee": float(fee), "total_debit": float(amount + fee), "currency": "GTQ"}
        )

    def _prepare_transfer(self, args: dict[str, Any]) -> ToolOutcome:
        source, dest_number, _, amount, fee = self._resolve(args)
        if amount > ASSISTANT_MAX_AMOUNT:
            return ToolOutcome(
                {
                    "error": "over_assistant_limit",
                    "limit": float(ASSISTANT_MAX_AMOUNT),
                    "message": "Monto sobre el límite del asistente: derivar a una persona.",
                }
            )
        return ToolOutcome(
            {
                "status": "pending_user_confirmation",
                "from_account": str(args.get("from_account")).upper(),
                "to_masked": mask(dest_number),
                "amount": float(amount),
                "fee": float(fee),
                "note": "El usuario debe confirmar con el botón; aún no se movió dinero.",
            },
            proposal={
                "fromAccountNumber": source["number"],
                "toAccountNumber": dest_number,
                "amount": float(amount),
                "fee": float(fee),
            },
        )
