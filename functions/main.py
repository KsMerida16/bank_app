import logging
from datetime import datetime, timezone
from decimal import Decimal
from typing import Any

from firebase_admin import firestore, initialize_app
from firebase_functions import https_fn, options
from google.cloud import firestore as gcf

import assistant_agent
import transfer_rules as rules
from bank_data import FirestoreBankData
from bank_tools import BankTools

initialize_app()
options.set_global_options(max_instances=10)


@https_fn.on_call()
def transfer_funds(req: https_fn.CallableRequest) -> dict[str, Any]:
    """Transfiere dinero entre dos cuentas.

    Entrada: {fromAccountNumber, toAccountNumber, amount, note?, operationId?}
    Salida:  {ok, newBalance, reference, fee, duplicate?}

    `operationId` (idempotencia): si se repite con los mismos datos, devuelve el
    resultado original sin volver a mover dinero; con datos distintos, se rechaza.
    """
    if req.auth is None:
        raise https_fn.HttpsError("unauthenticated", "Debes iniciar sesión.")

    data = req.data if isinstance(req.data, dict) else {}
    source_number = _required_text(data, "fromAccountNumber")
    dest_number = _required_text(data, "toAccountNumber")

    try:
        amount = rules.parse_amount(data.get("amount"))
        note = rules.clean_note(data.get("note"))
        operation_id = rules.clean_operation_id(data.get("operationId"))
        return _execute_transfer(
            req.auth.uid, source_number, dest_number, amount, note, operation_id
        )
    except rules.TransferError as err:
        raise https_fn.HttpsError(
            err.code, err.message, details={"reason": err.reason}
        ) from err


def _required_text(data: dict[str, Any], key: str) -> str:
    value = data.get(key)
    if not isinstance(value, str) or not value.strip():
        raise https_fn.HttpsError("invalid-argument", f"Falta el campo '{key}'.")
    return value.strip()


def _execute_transfer(
    uid, source_number, dest_number, amount, note, operation_id=None
) -> dict[str, Any]:
    db = firestore.client()
    accounts = db.collection("accounts")

    source_docs = list(accounts.where("number", "==", source_number).limit(1).stream())
    if not source_docs:
        raise rules.TransferError(
            "not-found", "La cuenta de origen no existe.", "source_not_found"
        )
    source_ref = source_docs[0].reference
    dest_docs = list(accounts.where("number", "==", dest_number).limit(1).stream())
    if not dest_docs:
        raise rules.TransferError(
            "not-found", "La cuenta de destino no existe.", "dest_not_found"
        )
    dest_ref = dest_docs[0].reference

    # Idempotencia: una operación por usuario e identificador.
    fingerprint = rules.operation_fingerprint(source_number, dest_number, amount)
    op_ref = (
        db.collection("operations").document(f"{uid}_{operation_id}")
        if operation_id
        else None
    )

    @gcf.transactional
    def run(transaction: gcf.Transaction) -> dict[str, Any]:
        # Todas las lecturas van antes de cualquier escritura.
        op_snap = op_ref.get(transaction=transaction) if op_ref else None
        if op_snap is not None and op_snap.exists:
            previous = op_snap.to_dict()
            if previous.get("request") != fingerprint:
                raise rules.TransferError(
                    "already-exists",
                    "Esta operación ya se usó con otros datos.",
                    "operation_conflict",
                )
            return {**previous["result"], "duplicate": True}

        source_snap = source_ref.get(transaction=transaction)
        dest_snap = dest_ref.get(transaction=transaction)
        source = source_snap.to_dict() if source_snap.exists else None
        dest = dest_snap.to_dict() if dest_snap.exists else None

        # La comisión se calcula aquí, en el servidor: el cliente no la envía.
        fee = (
            rules.calculate_fee(source, dest, amount)
            if source is not None and dest is not None
            else Decimal("0.00")
        )
        rules.validate_transfer(
            uid=uid,
            source_id=source_ref.id,
            source=source,
            dest_id=dest_ref.id,
            dest=dest,
            amount=amount,
            fee=fee,
        )
        new_source, new_dest = rules.apply_transfer(source, dest, amount, fee)
        now = datetime.now(timezone.utc)  # misma hora para los 3 movimientos
        debit, credit = rules.build_movements(
            now=now,
            amount=amount,
            source=source,
            dest=dest,
            note=note,
        )

        debit_ref = db.collection("movs").document()
        credit_ref = db.collection("movs").document()
        transaction.update(source_ref, {"balance": new_source})
        transaction.update(dest_ref, {"balance": new_dest})
        transaction.set(debit_ref, debit)
        transaction.set(credit_ref, credit)
        fee_movement = rules.build_fee_movement(now=now, fee=fee, source=source)
        if fee_movement is not None:
            transaction.set(db.collection("movs").document(), fee_movement)
        result = {
            "ok": True,
            "newBalance": new_source,
            "reference": debit_ref.id,
            "fee": float(fee),
        }
        if op_ref is not None:
            transaction.set(
                op_ref,
                {
                    "user_id": uid,
                    "request": fingerprint,
                    "result": result,
                    "created_at": now,
                },
            )
        return result

    return run(db.transaction())


ASSISTANT_DAILY_LIMIT = 40


@https_fn.on_call()
def assistant_chat(req: https_fn.CallableRequest) -> dict[str, Any]:
    """Asistente con IA: entiende texto libre y elige herramientas del banco.

    Entrada: {message, history?: [{role, content}]}
    Salida:  {reply, proposal?: {fromAccountNumber, toAccountNumber, amount, fee}}

    No mueve dinero: si el usuario pide transferir, devuelve una `proposal` que
    la app muestra para que el usuario la confirme; la transferencia real la
    hace `transfer_funds`. La clave del modelo vive solo aquí (variable de
    entorno `ANTHROPIC_API_KEY`), nunca en la app ni en el repositorio.
    """
    if req.auth is None:
        raise https_fn.HttpsError("unauthenticated", "Debes iniciar sesión.")

    data = req.data if isinstance(req.data, dict) else {}
    message = data.get("message")
    if not isinstance(message, str) or not message.strip():
        raise https_fn.HttpsError("invalid-argument", "Escribe tu consulta.")
    message = message.strip()
    if len(message) > assistant_agent.MAX_MESSAGE_LENGTH:
        raise https_fn.HttpsError(
            "invalid-argument",
            "La consulta es demasiado larga.",
            details={"reason": "message_too_long"},
        )

    llm = assistant_agent.llm_from_env()
    if llm is None:
        raise https_fn.HttpsError(
            "failed-precondition",
            "El asistente inteligente no está configurado.",
            details={"reason": "ai_not_configured"},
        )

    db = firestore.client()
    _consume_assistant_quota(db, req.auth.uid)

    tools = BankTools(req.auth.uid, FirestoreBankData(db))
    try:
        result = assistant_agent.run_agent(
            message, data.get("history"), tools, llm
        )
    except assistant_agent.AgentUnavailable as err:
        logging.warning("assistant_chat: el modelo no respondió (%s)", err)
        raise https_fn.HttpsError(
            "unavailable",
            "El asistente inteligente no está disponible.",
            details={"reason": "ai_unavailable"},
        ) from err

    return {"reply": result.reply, "proposal": result.proposal}


def _consume_assistant_quota(db, uid: str) -> None:
    """Tope diario por usuario para acotar el gasto de tokens."""
    today = datetime.now(timezone.utc).strftime("%Y%m%d")
    ref = db.collection("assistant_usage").document(f"{uid}_{today}")

    @gcf.transactional
    def consume(transaction: gcf.Transaction) -> None:
        snap = ref.get(transaction=transaction)
        count = (snap.to_dict() or {}).get("count", 0) if snap.exists else 0
        if count >= ASSISTANT_DAILY_LIMIT:
            raise https_fn.HttpsError(
                "resource-exhausted",
                "Llegaste al límite diario del asistente.",
                details={"reason": "ai_quota"},
            )
        transaction.set(ref, {"user_id": uid, "count": count + 1, "day": today})

    consume(db.transaction())
