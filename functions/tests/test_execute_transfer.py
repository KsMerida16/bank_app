from decimal import Decimal
from itertools import count

import pytest

import transfer_rules as rules

main = pytest.importorskip("main")  # requiere firebase_functions / firebase_admin


class FakeSnap:
    def __init__(self, ref):
        self.id = ref.id
        self.reference = ref
        self.exists = ref.exists
        self._data = dict(ref.data) if ref.exists else None

    def to_dict(self):
        return self._data


class FakeRef:
    def __init__(self, store, collection, doc_id):
        self.store, self.collection, self.id = store, collection, doc_id

    @property
    def exists(self):
        return self.id in self.store[self.collection]

    @property
    def data(self):
        return self.store[self.collection].get(self.id, {})

    def get(self, transaction=None):
        return FakeSnap(self)


class FakeQuery:
    def __init__(self, refs):
        self._refs = refs

    def limit(self, _n):
        return self

    def stream(self):
        return [FakeSnap(ref) for ref in self._refs]


class FakeCollection:
    _ids = count(1)

    def __init__(self, store, name):
        self.store, self.name = store, name

    def document(self, doc_id=None):
        return FakeRef(self.store, self.name, doc_id or f"auto-{next(self._ids)}")

    def where(self, field, _op, value):
        refs = [
            FakeRef(self.store, self.name, doc_id)
            for doc_id, data in self.store[self.name].items()
            if data.get(field) == value
        ]
        return FakeQuery(refs)


class FakeTransaction:
    def update(self, ref, data):
        ref.store[ref.collection][ref.id].update(data)

    def set(self, ref, data):
        ref.store[ref.collection][ref.id] = dict(data)


class FakeDb:
    def __init__(self, store):
        self.store = store

    def collection(self, name):
        return FakeCollection(self.store, name)

    def transaction(self):
        return FakeTransaction()


@pytest.fixture
def store(monkeypatch):
    data = {
        "accounts": {
            "acc-1": {"user_id": "uid-1", "number": "1000001111", "currency": "GTQ", "balance": 500.0},
            "acc-2": {"user_id": "uid-2", "number": "2000002222", "currency": "GTQ", "balance": 100.0},
        },
        "movs": {},
        "operations": {},
    }
    db = FakeDb(data)
    monkeypatch.setattr(main.firestore, "client", lambda: db)
    # La transacción real necesita Firestore: aquí el decorador no hace nada.
    monkeypatch.setattr(main.gcf, "transactional", lambda fn: fn)
    return data


def test_transferencia_exitosa_mueve_el_dinero_y_registra_movimientos(store):
    result = main._execute_transfer("uid-1", "1000001111", "2000002222", Decimal("150.25"), "pago")

    assert result["ok"] is True
    assert result["newBalance"] == 349.75
    assert store["accounts"]["acc-1"]["balance"] == 349.75
    assert store["accounts"]["acc-2"]["balance"] == 250.25
    movs = list(store["movs"].values())
    assert sorted(m["sign"] for m in movs) == ["+", "-"]
    assert {m["user_id"] for m in movs} == {"uid-1", "uid-2"}


def test_saldo_insuficiente_no_escribe_nada(store):
    with pytest.raises(rules.TransferError) as info:
        main._execute_transfer("uid-1", "1000001111", "2000002222", Decimal("999"), "")

    assert info.value.code == "failed-precondition"
    assert store["accounts"]["acc-1"]["balance"] == 500.0
    assert store["accounts"]["acc-2"]["balance"] == 100.0
    assert store["movs"] == {}


def test_destino_inexistente(store):
    with pytest.raises(rules.TransferError) as info:
        main._execute_transfer("uid-1", "1000001111", "9999999999", Decimal("10"), "")
    assert info.value.code == "not-found"
    assert store["movs"] == {}


def test_no_se_puede_usar_una_cuenta_de_origen_ajena(store):
    with pytest.raises(rules.TransferError) as info:
        main._execute_transfer("uid-1", "2000002222", "1000001111", Decimal("10"), "")
    assert info.value.code == "permission-denied"
    assert store["accounts"]["acc-2"]["balance"] == 100.0


def test_origen_inexistente(store):
    with pytest.raises(rules.TransferError) as info:
        main._execute_transfer("uid-1", "0000000000", "2000002222", Decimal("10"), "")
    assert info.value.code == "not-found"
    assert store["movs"] == {}


def test_bajo_el_umbral_no_hay_comision(store):
    result = main._execute_transfer("uid-1", "1000001111", "2000002222", Decimal("499.99"), "")

    assert result["fee"] == 0.0
    assert store["accounts"]["acc-1"]["balance"] == 0.01
    assert len(store["movs"]) == 2


def test_transferencia_a_terceros_cobra_comision(store):
    store["accounts"]["acc-1"]["balance"] = 5000.0
    result = main._execute_transfer("uid-1", "1000001111", "2000002222", Decimal("1000"), "")

    assert result["fee"] == 10.0
    assert result["newBalance"] == 3990.0  # 5000 - 1000 - 10
    assert store["accounts"]["acc-1"]["balance"] == 3990.0
    assert store["accounts"]["acc-2"]["balance"] == 1100.0  # recibe solo el monto
    fees = [m for m in store["movs"].values() if m["category"] == "Fee"]
    assert len(fees) == 1
    assert fees[0]["amount"] == 10.0
    assert fees[0]["user_id"] == "uid-1"
    assert fees[0]["product_id"] == "1000001111"
    products = sorted(m["product_id"] for m in store["movs"].values())
    assert products == ["1000001111", "1000001111", "2000002222"]
    assert len(store["movs"]) == 3


def test_entre_cuentas_propias_no_hay_comision(store):
    store["accounts"]["acc-1"]["balance"] = 5000.0
    store["accounts"]["acc-3"] = {
        "user_id": "uid-1", "number": "1000003333", "currency": "GTQ", "balance": 0.0,
    }
    result = main._execute_transfer("uid-1", "1000001111", "1000003333", Decimal("1000"), "")

    assert result["fee"] == 0.0
    assert store["accounts"]["acc-1"]["balance"] == 4000.0
    assert store["accounts"]["acc-3"]["balance"] == 1000.0
    assert len(store["movs"]) == 2


def test_el_saldo_debe_cubrir_la_comision(store):
    # 998 + comisión 9.98 = 1007.98 > 1000: no se escribe nada.
    store["accounts"]["acc-1"]["balance"] = 1000.0
    with pytest.raises(rules.TransferError) as info:
        main._execute_transfer("uid-1", "1000001111", "2000002222", Decimal("998"), "")
    assert info.value.code == "failed-precondition"
    assert store["accounts"]["acc-1"]["balance"] == 1000.0
    assert store["movs"] == {}


OP_ID = "op-0123456789abcdef"


def test_misma_operacion_no_se_repite(store):
    first = main._execute_transfer(
        "uid-1", "1000001111", "2000002222", Decimal("100"), "", OP_ID
    )
    second = main._execute_transfer(
        "uid-1", "1000001111", "2000002222", Decimal("100"), "", OP_ID
    )

    assert "duplicate" not in first
    assert second["duplicate"] is True
    assert second["reference"] == first["reference"]
    assert second["newBalance"] == first["newBalance"]
    assert store["accounts"]["acc-1"]["balance"] == 400.0  # solo se descontó una vez
    assert store["accounts"]["acc-2"]["balance"] == 200.0
    assert len(store["movs"]) == 2
    assert len(store["operations"]) == 1


def test_mismo_identificador_con_otros_datos_se_rechaza(store):
    main._execute_transfer("uid-1", "1000001111", "2000002222", Decimal("100"), "", OP_ID)

    with pytest.raises(rules.TransferError) as info:
        main._execute_transfer(
            "uid-1", "1000001111", "2000002222", Decimal("200"), "", OP_ID
        )

    assert info.value.code == "already-exists"
    assert info.value.reason == "operation_conflict"
    assert store["accounts"]["acc-1"]["balance"] == 400.0


def test_un_fallo_no_consume_el_identificador(store):
    with pytest.raises(rules.TransferError):
        main._execute_transfer(
            "uid-1", "1000001111", "2000002222", Decimal("999"), "", OP_ID
        )
    assert store["operations"] == {}

    result = main._execute_transfer(
        "uid-1", "1000001111", "2000002222", Decimal("100"), "", OP_ID
    )
    assert result["ok"] is True
    assert store["accounts"]["acc-1"]["balance"] == 400.0


def test_sin_identificador_funciona_como_antes(store):
    main._execute_transfer("uid-1", "1000001111", "2000002222", Decimal("10"), "")
    main._execute_transfer("uid-1", "1000001111", "2000002222", Decimal("10"), "")

    assert store["accounts"]["acc-1"]["balance"] == 480.0
    assert store["operations"] == {}


def test_el_identificador_es_por_usuario(store):
    store["accounts"]["acc-2"]["balance"] = 500.0
    main._execute_transfer("uid-1", "1000001111", "2000002222", Decimal("10"), "", OP_ID)
    result = main._execute_transfer(
        "uid-2", "2000002222", "1000001111", Decimal("10"), "", OP_ID
    )

    assert "duplicate" not in result
    assert len(store["operations"]) == 2


def test_los_errores_de_negocio_traen_un_motivo_estable(store):
    with pytest.raises(rules.TransferError) as info:
        main._execute_transfer("uid-1", "1000001111", "2000002222", Decimal("999"), "")
    assert info.value.reason == "insufficient_funds"

    with pytest.raises(rules.TransferError) as info:
        main._execute_transfer("uid-1", "1000001111", "9999999999", Decimal("10"), "")
    assert info.value.reason == "dest_not_found"
