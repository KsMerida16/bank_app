"""Acceso a Firestore para las herramientas del asistente (solo lectura)."""

from __future__ import annotations

from typing import Any


class FirestoreBankData:
    def __init__(self, db) -> None:
        self._db = db

    def accounts_of(self, uid: str) -> list[dict[str, Any]]:
        docs = self._db.collection("accounts").where("user_id", "==", uid).stream()
        return [{**d.to_dict(), "id": d.id} for d in docs]

    def favorites_of(self, uid: str) -> list[dict[str, Any]]:
        docs = self._db.collection("users").document(uid).collection("favorites").stream()
        return [d.to_dict() for d in docs]

    def account_by_number(self, number: str) -> dict[str, Any] | None:
        docs = list(
            self._db.collection("accounts").where("number", "==", number).limit(1).stream()
        )
        return {**docs[0].to_dict(), "id": docs[0].id} if docs else None
