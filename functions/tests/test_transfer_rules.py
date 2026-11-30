from datetime import datetime, timezone
from decimal import Decimal

import pytest

import transfer_rules as rules

UID = "uid-1"
SOURCE = {"user_id": UID, "number": "1000001111", "currency": "GTQ", "balance": 1000.0}
DEST = {"user_id": "uid-2", "number": "2000002222", "currency": "GTQ", "balance": 50.5}


def _validate(**overrides):
    args = dict(
        uid=UID,
        source_id="acc-1",
        source=SOURCE,
        dest_id="acc-2",
        dest=DEST,
        amount=Decimal("100.00"),
    )
    args.update(overrides)
    rules.validate_transfer(**args)


def _code_of(call):
    with pytest.raises(rules.TransferError) as info:
        call()
    return info.value.code


# --- parse_amount -----------------------------------------------------------
def test_parse_amount_acepta_numeros_y_texto():
    assert rules.parse_amount(100) == Decimal("100.00")
    assert rules.parse_amount("25.5") == Decimal("25.50")
    assert rules.parse_amount(0.1) == Decimal("0.10")


@pytest.mark.parametrize("raw", [None, True, "abc", "NaN", "inf", 0, -5, "0"])
def test_parse_amount_rechaza_invalidos(raw):
    assert _code_of(lambda: rules.parse_amount(raw)) == "invalid-argument"


def test_parse_amount_rechaza_mas_de_dos_decimales():
    assert _code_of(lambda: rules.parse_amount("10.005")) == "invalid-argument"


def test_parse_amount_respeta_el_maximo():
    assert rules.parse_amount("50000") == Decimal("50000.00")
    assert _code_of(lambda: rules.parse_amount("50000.01")) == "invalid-argument"


# --- clean_note -------------------------------------------------------------
def test_clean_note_normaliza_y_limita():
    assert rules.clean_note(None) == ""
    assert rules.clean_note("  hola   mundo ") == "hola mundo"
    assert len(rules.clean_note("x" * 500)) == rules.MAX_NOTE_LENGTH
    assert _code_of(lambda: rules.clean_note(123)) == "invalid-argument"


# --- validate_transfer ------------------------------------------------------
def test_validate_transfer_ok():
    _validate()  # no lanza


def test_cuenta_origen_inexistente():
    assert _code_of(lambda: _validate(source=None)) == "not-found"


def test_cuenta_destino_inexistente():
    assert _code_of(lambda: _validate(dest=None)) == "not-found"


def test_no_se_puede_transferir_desde_cuenta_ajena():
    assert _code_of(lambda: _validate(uid="otro-usuario")) == "permission-denied"


def test_origen_y_destino_iguales():
    assert _code_of(lambda: _validate(dest_id="acc-1")) == "invalid-argument"


def test_monedas_distintas():
    dest = {**DEST, "currency": "USD"}
    assert _code_of(lambda: _validate(dest=dest)) == "failed-precondition"


def test_saldo_insuficiente():
    assert (
        _code_of(lambda: _validate(amount=Decimal("1000.01"))) == "failed-precondition"
    )


def test_puede_transferir_todo_el_saldo():
    _validate(amount=Decimal("1000.00"))


# --- apply_transfer ---------------------------------------------------------
def test_apply_transfer_mueve_el_dinero_sin_errores_de_punto_flotante():
    new_source, new_dest = rules.apply_transfer(SOURCE, DEST, Decimal("0.10"))
    assert new_source == 999.9
    assert new_dest == 50.6


# --- build_movements --------------------------------------------------------
NOW = datetime(2026, 11, 25, 3, 30, 15, 123456, tzinfo=timezone.utc)


def test_build_movements_formato_de_la_app():
    debit, credit = rules.build_movements(
        now=NOW, amount=Decimal("100.00"), source=SOURCE, dest=DEST, note="renta"
    )
    # 03:30 UTC = 21:30 del día anterior en Guatemala (UTC-6)
    assert debit["date"] == "2026-11-24"
    assert debit["timestamp"] == "2026-11-24T21:30:15.123456"
    assert (debit["type"], debit["sign"], debit["user_id"]) == ("Débito", "-", UID)
    assert (credit["type"], credit["sign"], credit["user_id"]) == (
        "Crédito",
        "+",
        "uid-2",
    )
    assert debit["amount"] == credit["amount"] == 100.0
    assert debit["category"] == credit["category"] == "Transfer"
    assert "renta" in debit["description"]


def test_los_timestamps_son_unicos_aunque_las_cuentas_sean_del_mismo_usuario():
    mine = {**DEST, "user_id": UID}
    debit, credit = rules.build_movements(
        now=NOW, amount=Decimal("5"), source=SOURCE, dest=mine
    )
    assert debit["user_id"] == credit["user_id"]
    assert debit["timestamp"] != credit["timestamp"]


def test_la_descripcion_no_expone_el_numero_completo():
    debit, credit = rules.build_movements(
        now=NOW, amount=Decimal("5"), source=SOURCE, dest=DEST
    )
    assert "2000002222" not in debit["description"]
    assert "****2222" in debit["description"]
    assert "1000001111" not in credit["description"]
    assert "****1111" in credit["description"]