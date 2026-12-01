from datetime import datetime, timezone
from decimal import Decimal
from typing import Any

from firebase_admin import firestore, initialize_app
from firebase_functions import https_fn, options
from google.cloud import firestore as gcf

import transfer_rules as rules

initialize_app()
options.set_global_options(max_instances=10)


@https_fn.on_call()
def transfer_funds(req: https_fn.CallableRequest) -> dict[str, Any]:
    """Transfiere dinero entre dos cuentas.

    Entrada: {fromAccountNumber, toAccountNumber, amount, note?}
    Salida:  {ok, newBalance, reference, fee}
    """
    if req.auth is None:
        raise https_fn.HttpsError("unauthenticated", "Debes iniciar sesión.")

    data = req.data if isinstance(req.data, dict) else {}
    source_number = _required_text(data, "fromAccountNumber")
    dest_number = _required_text(data, "toAccountNumber")

    try:
        amount = rules.parse_amount(data.get("amount"))
        note = rules.clean_note(data.get("note"))
        return _execute_transfer(req.auth.uid, source_number, dest_number, amount, note)
    except rules.TransferError as err:
        raise https_fn.HttpsError(err.code, err.message) from err


def _required_text(data: dict[str, Any], key: str) -> str:
    value = data.get(key)
    if not isinstance(value, str) or not value.strip():
        raise https_fn.HttpsError("invalid-argument", f"Falta el campo '{key}'.")
    return value.strip()


def _execute_transfer(uid, source_number, dest_number, amount, note) -> dict[str, Any]:
    db = firestore.client()
    accounts = db.collection("accounts")

    source_docs = list(accounts.where("number", "==", source_number).limit(1).stream())
    if not source_docs:
        raise rules.TransferError("not-found", "La cuenta de origen no existe.")
    source_ref = source_docs[0].reference
    dest_docs = list(accounts.where("number", "==", dest_number).limit(1).stream())
    if not dest_docs:
        raise rules.TransferError("not-found", "La cuenta de destino no existe.")
    dest_ref = dest_docs[0].reference

    @gcf.transactional
    def run(transaction: gcf.Transaction) -> dict[str, Any]:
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
        return {
            "ok": True,
            "newBalance": new_source,
            "reference": debit_ref.id,
            "fee": float(fee),
        }

    return run(db.transaction())
