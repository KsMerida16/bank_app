# Plan 011 — Idempotencia y errores traducidos

Backend (`functions/`):
- `transfer_rules.py`: `TransferError(code, message, reason)`, `clean_operation_id`, `operation_fingerprint`.
- `main.py`: lee `operationId`; en la transacción consulta `operations/{uid}_{id}` antes de escribir; si existe compara huella y devuelve el resultado o rechaza; si no, lo guarda junto con el resto. Los errores salen como `HttpsError(code, message, details={"reason": ...})`.

App:
- `core/utils/operation_id.dart`: `generateOperationId`.
- `TransferRequest.operationId`, `TransfersFunctionsDataSource` y `TransfersRepositoryImpl` lo envían si existe.
- `Failure.reason` (Validation/NotFound/Permission) y `mapToFailure` lo extrae de `FirebaseFunctionsException.details`.
- `core/errors/failure_text.dart`: `localizedFailureMessage`.
- `transfer_view.dart` y `assistant_controller.dart` conservan el identificador entre reintentos; `TransferError` y el asistente muestran el mensaje traducido.
- l10n es/en: claves `err*`.
- Pruebas: pytest (`test_execute_transfer.py`, `test_transfer_rules.py`) y Flutter (`operation_id_test.dart`, `error_mapper_test.dart`, `assistant_controller_test.dart`).
