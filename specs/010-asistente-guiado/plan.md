# Plan 010 — Asistente guiado

Dentro de la feature `transfers`:
- `domain/assistant/assistant_models.dart`: pasos, tipos de mensaje, borrador de transferencia, estado. Dart puro, sin Flutter.
- `presentation/state/assistant_controller.dart`: `AssistantController` (máquina de estados). Dependencias inyectadas como funciones (`loadAccounts`, `loadFavorites`, `transfer`) para probarlo sin Firebase. Constantes `maxAmount = 5000` y `maxFailedAttempts = 2`.
- `presentation/assistant/assistant_page.dart`: conversación con burbujas y botones; el texto se localiza en la vista a partir del tipo de mensaje.
- Ruta `/assistant` y acceso rápido "Asistente" en el dashboard.
- Reutiliza `TransferFundsUseCase`, favoritas y `notifyTransferDone`.
- l10n es/en: claves `assistant*`.
- Pruebas: `test/features/transfers/assistant_controller_test.dart` (casos tipo evals).
