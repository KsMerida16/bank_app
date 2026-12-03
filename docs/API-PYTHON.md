# Servicio de validación en Python (HU 5.1)

El servicio auxiliar de validaciones de negocio vive en `functions/` (Python 3.13) y se despliega como
**Cloud Functions de Firebase** que hablan HTTP con el protocolo *callable*. Antes de registrar una transferencia
aplica las reglas de negocio y, solo si pasan, la ejecuta en una **transacción atómica** de Firestore.

| Archivo | Responsabilidad |
|---|---|
| `functions/transfer_rules.py` | Reglas de negocio puras (sin Firebase): montos, comisiones, propiedad, saldo, idempotencia |
| `functions/main.py` | Funciones `transfer_funds` y `assistant_chat` |
| `functions/tests/` | 92 pruebas con `pytest` |

## Cómo se invoca
- **Desde la app**: `FirebaseFunctions.instance.httpsCallable('transfer_funds')` (adjunta el ID token solo).
- **Desde la API Node**: `POST {base}/{proyecto}/us-central1/transfer_funds`, cabecera `Authorization: Bearer <ID token>`
  y cuerpo `{"data": {...}}`. Respuesta: `{"result": {...}}` o `{"error": {"status", "message", "details"}}`.
- Emulador: `http://127.0.0.1:5001/bankpick-dev/us-central1/transfer_funds`.

## `transfer_funds`
Entrada (`data`):

| Campo | Tipo | Obligatorio | Regla |
|---|---|---|---|
| `fromAccountNumber` | texto | Sí | Cuenta propia |
| `toAccountNumber` | texto | Sí | Cuenta existente, distinta del origen |
| `amount` | número | Sí | > 0, máximo 2 decimales, máximo Q 50,000.00 |
| `note` | texto | No | Máximo 100 caracteres |
| `operationId` | texto | No | 16–64 caracteres (`A-Za-z0-9_-`); idempotencia |

Salida: `{ok, newBalance, reference, fee, duplicate?}`.

### Reglas de negocio que valida
1. Usuario autenticado.
2. Monto válido (positivo, 2 decimales, tope).
3. Cuenta de origen y de destino existentes.
4. La cuenta de origen pertenece al usuario.
5. Origen y destino distintos y de la misma moneda.
6. Saldo suficiente para el monto **más** la comisión.
7. **Comisión** (siempre calculada en el servidor): 0 entre cuentas propias o si el monto es menor de Q 500.00;
   desde Q 500.00, 1 % con mínimo Q 5.00 y máximo Q 50.00.
8. **Idempotencia**: el mismo `operationId` con los mismos datos devuelve el resultado original
   (`duplicate: true`) sin mover dinero; con datos distintos se rechaza (`operation_conflict`).

### Errores (`reason` estable, independiente del idioma)
| `code` (HttpsError) | `reason` | Significado |
|---|---|---|
| `unauthenticated` | — | Falta sesión |
| `invalid-argument` | `amount_invalid`, `amount_positive`, `amount_decimals`, `amount_max` | Monto inválido |
| `invalid-argument` | `note_invalid`, `operation_invalid` | Nota u operationId inválidos |
| `invalid-argument` | `same_account` | Origen igual al destino |
| `not-found` | `source_not_found`, `dest_not_found` | Cuenta inexistente |
| `permission-denied` | `not_owner` | La cuenta de origen no es del usuario |
| `failed-precondition` | `currency_mismatch`, `insufficient_funds` | Moneda distinta o saldo insuficiente |
| `already-exists` | `operation_conflict` | `operationId` reutilizado con otros datos |

### Ejemplo
```json
// Petición
{"data": {"fromAccountNumber": "10000001111", "toAccountNumber": "10100001112",
          "amount": 500, "operationId": "demo-operation-0001"}}
// Respuesta
{"result": {"ok": true, "newBalance": 11995.5, "reference": "AbC123", "fee": 5.0}}
```

## `assistant_chat`
Entrada: `{message (máx. 300 caracteres), history?}`. Salida: `{reply, proposal?}`. No mueve dinero: devuelve una
propuesta que el usuario confirma en la app (la transferencia real la hace `transfer_funds`). Errores:
`ai_not_configured`, `ai_unavailable`, `ai_quota` (40 consultas por usuario y día), `message_too_long`.
Detalle del agente y sus defensas: [`IA.md`](IA.md).

## Probar el servicio
```powershell
cd functions
.\venv\Scripts\Activate.ps1
pytest -q          # 92 pruebas, no necesitan emuladores
```
Con emuladores levantados (README principal) se prueba de punta a punta desde la app o desde la API Node
(`api/README.md`).
