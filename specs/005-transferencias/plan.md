# Plan — Transferencias

## Backend (`functions/`, Python 3.13, Cloud Functions 2ª gen)
- `transfer_rules.py`: reglas de negocio puras (sin Firebase): `parse_amount`, `clean_note`,
  `validate_transfer`, `apply_transfer`, `build_movements`. Se prueba con pytest sin emuladores.
- `main.py`: función callable `transfer_funds`. Verifica sesión, busca cuentas por número y ejecuta
  una transacción de Firestore que valida, actualiza saldos y crea los dos movimientos.

## App (Flutter)
- `domain`: `TransferRequest`, `TransferReceipt`, `TransfersRepository`, `TransferFundsUseCase`.
- `data`: `TransfersFunctionsDataSource` (llama a la función callable) y `TransfersRepositoryImpl`
  (traduce `FirebaseFunctionsException` a `Failure` con `mapToFailure`).
- `presentation`: `TransferNotifier` (idle / loading / success / error) y `TransferPage`.
- DI: `features/transfers/di/transfers_providers.dart`; `firebaseFunctionsProvider` en `core_providers`.

## Decisiones
- El servidor es la única fuente de verdad: las reglas de Firestore deniegan toda escritura del cliente.
- Se identifica la cuenta de origen por su número (el cliente no conoce el id del documento).
- Monto como texto + `Decimal` en el servidor.
- Demostración con emuladores de Firebase (Auth, Firestore, Functions) porque el despliegue de
  funciones requiere plan Blaze; el modo se activa con `--dart-define=USE_EMULATOR=true` solo en debug.
- HTTP sin cifrar permitido únicamente en la variante debug de Android, para hablar con los emuladores.

## Pruebas
- Backend: `functions/tests/test_transfer_rules.py` y `test_execute_transfer.py` (29 pruebas).
- App: `test/features/transfers/transfer_notifier_test.dart`.
- CI: job `functions` (pytest) y job `quality` (analyze + test).