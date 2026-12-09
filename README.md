# BankPick — bank_app (Proyecto Integrador Acelera TI · Flutter BAM)

App bancaria móvil en Flutter con Firebase.

| Área | Tecnología |
|---|---|
| UI | Flutter 3.x, Material 3, tema claro/oscuro, i18n es/en |
| Estado | Riverpod |
| Navegación | go_router (rutas protegidas) |
| Backend | Firebase Auth, Firestore, Cloud Messaging · Cloud Functions en Python (`functions/`) |
| Arquitectura | Clean Architecture + modularización por feature |
| Calidad | mocktail, flutter_test, pytest, GitHub Actions |
| IA | Spec-Driven Development (`specs/`), `AGENTS.md`, Graphify, MCP (`.mcp.json`), skill `/validar-cambios` |

## Ejecutar
```bash
flutter pub get
flutter run -t lib/main_dev.dart        # dev   (env_dev.json)
flutter run -t lib/main_prod.dart       # prod  (env_prod.json)
```

## Generación de código
```bash
dart run build_runner build --delete-conflicting-outputs   # freezed + json_serializable
flutter gen-l10n
```

## Calidad
```bash
dart format lib test
flutter analyze
flutter test --coverage
```
CI (`.github/workflows/ci.yml`) ejecuta análisis y tests en cada push/PR y compila un APK dev en `master`.

## Documentación
- [Arquitectura](docs/ARCHITECTURE.md)
- [Mapa de evidencias vs. rúbrica](docs/RUBRICA.md)
- [Guía de sustentación](docs/SUSTENTACION.md)
- [Specs (SDD)](specs/) · [Constitución](specs/constitution.md) · [AGENTS.md](AGENTS.md)
- [Documentación Sprint 4](doc/sprint4/Sprint4-Documentation.md)
- [Uso de IA y agentes](docs/IA.md) · [Evidencias](docs/evidencias/)
- [Evals del asistente guiado](docs/ASISTENTE-EVALS.md) · [Rendimiento](docs/PERFORMANCE.md)
- [Seed de datos demo](tools/seed/)

## Backend de transferencias y demostración con emuladores
Las transferencias las ejecuta la Cloud Function `transfer_funds` (Python), que valida la sesión y las reglas
de negocio y mueve el dinero en una transacción atómica. El cliente no puede escribir saldos ni movimientos
(`firestore.rules`). Como desplegar funciones requiere plan Blaze, la demostración usa los emuladores de Firebase.

Requisitos: Firebase CLI, Java 21+, Python 3.13 (entorno virtual en `functions/venv`), Node.js.

```bash
# Una sola vez
cd functions && python -m venv venv && venv/Scripts/pip install -r requirements.txt   # Windows
```

### Opción A: Firebase real (demo y sustentación)
Proyecto `bankpick-dev` (plan Blaze; Authentication con correo y contraseña habilitado).
1. **Desplegar** (una vez): `firebase deploy --only firestore:rules,firestore:indexes,functions --project bankpick-dev`.
   Las funciones leen sus variables de `functions/.env.bankpick-dev` (GEMINI_API_KEY, etc.; ignorado por git, nunca se sube).
   Espera a que el índice compuesto de `movs` aparezca "Habilitado" en la consola (Firestore → Índices).
2. **Datos demo** (una vez, en `tools/seed`; usa una cuenta de servicio fuera del repo y tu propia contraseña de 8+ caracteres):
   ```powershell
   $env:GOOGLE_APPLICATION_CREDENTIALS="<ruta a tu JSON de cuenta de servicio, fuera del repo>"
   $env:GCLOUD_PROJECT="bankpick-dev"
   $env:SEED_PASSWORD="<tu contraseña>"
   npm install
   node seed.js --yes
   ```
3. **App**: `flutter run -t lib/main_dev.dart` (sin `USE_EMULATOR`; el log muestra `[EMULATORS] DESACTIVADOS: usando Firebase real`).
   En Android, si el inicio de sesión falla, agrega la huella SHA-1 de tu equipo en la consola de Firebase.

### Opción B: emuladores locales (desarrollo)
1. **Emuladores** (terminal 1): `firebase emulators:start --project bankpick-dev`
2. **Datos demo** (terminal 2, en `tools/seed`; elige tu propia contraseña de 8+ caracteres, no se guarda en el repo):
   ```powershell
   $env:FIRESTORE_EMULATOR_HOST="127.0.0.1:8085"
   $env:FIREBASE_AUTH_EMULATOR_HOST="127.0.0.1:9099"
   $env:GCLOUD_PROJECT="bankpick-dev"
   $env:SEED_PASSWORD="<tu contraseña>"
   npm install
   node seed.js --yes
   ```
3. **App** (terminal 3): `flutter run -t lib/main_dev.dart --dart-define=USE_EMULATOR=true`
   (en un celular físico agrega `--dart-define=EMULATOR_HOST=<IP de tu PC>`).

Usuarios demo: `ana.demo@example.com` y `carlos.demo@example.com`. Prueba: Ana transfiere a la cuenta
`10100001112` de Carlos; el saldo y los movimientos se actualizan en ambas cuentas.
Pruebas del backend: `cd functions && pytest -q`.

### Funciones de transferencias
- **Comisiones** (calculadas solo en el servidor): sin comisión entre cuentas propias ni por debajo de Q 500.00;
  desde Q 500.00 se cobra 1 % con un máximo de Q 50.00. El origen paga monto + comisión, el destino recibe el
  monto, y la comisión queda como movimiento aparte (categoría "Fee"). Spec: `specs/006-comisiones/`.
- **Movimientos por producto**: el dashboard muestra solo los movimientos de la tarjeta o cuenta que está en el
  carrusel (campo `product_id` + índices compuestos en `firestore.indexes.json`). Spec: `specs/007-movimientos-por-producto/`.
  Los movimientos creados antes de este cambio no tienen `product_id`; para la demo se vuelve a correr el seed.
- **Cuentas favoritas**: se guarda una cuenta destino con alias (estrella junto al campo), se reutiliza con un
  toque y se elimina desde el chip. Se guardan en `users/{uid}/favorites`; es la única escritura permitida al
  cliente (preferencias, no datos bancarios). Spec: `specs/008-favoritos/`.
- **Idempotencia y errores traducidos**: cada transferencia lleva un `operationId`; si se repite (reintento, doble toque,
  respuesta perdida) el servidor devuelve el resultado original sin mover dinero otra vez. Los errores del servidor traen
  un motivo estable y la app los muestra en es/en. Spec: `specs/011-idempotencia-errores/`.
- **Notificaciones por acciones**: al completarse una transferencia se muestra una notificación local y queda en la
  pantalla de notificaciones (solo monto, últimos 4 dígitos y comisión). Spec: `specs/009-notificaciones-acciones/`.
  Avisar al destinatario requiere FCM desde el servidor (plan Blaze): hoja de ruta.
- **Asistente con IA y MCP** (acceso rápido "Asistente" en el dashboard): botones para consultar saldo, ver favoritas y
  transferir paso a paso, y una caja de texto libre atendida por un modelo de IA (Gemini; también admite Claude) en la Cloud Function `assistant_chat`. El modelo
  decide qué herramienta usar (`get_balances`, `list_favorites`, `quote_fee`, `prepare_transfer`); solo *prepara* la
  transferencia y el usuario la confirma. Tope de Q 5,000, texto tratado como dato, cuotas por usuario y derivación
  tras 2 fallos. Las herramientas también se exponen como servidor MCP (`functions/mcp_server.py`). Specs:
  `specs/010-asistente-guiado/` y `specs/013-asistente-ia-mcp/`; evaluación: `docs/ASISTENTE-EVALS.md`.

### Activar la IA del asistente (local, con emuladores)
1. Crea una clave gratuita en Google AI Studio (aistudio.google.com, "Get API key").
2. Crea `functions/.env.local` (ya está ignorado por git) con una sola línea, sin comillas ni espacios:
   `GEMINI_API_KEY=<tu clave>`. Si el modelo por defecto no está disponible para tu clave, agrega
   `GEMINI_MODEL=<nombre del modelo que muestra AI Studio>`. Si responde lento, agrega `GEMINI_THINKING_LEVEL=LOW` (limita el razonamiento de los modelos Gemini 3). `GEMINI_MODEL` acepta varios nombres separados por coma: si el primero está saturado (HTTP 503/429) se usa el siguiente. (Alternativa: `ANTHROPIC_API_KEY` para usar Claude.)
3. Reinicia los emuladores. Sin clave, el asistente muestra que la IA no está disponible y los botones siguen funcionando.
4. Nunca pongas la clave en el código, en la app ni en un commit. En producción se usaría Secret Manager.

## API en Node.js + TypeScript (módulo 6)
Carpeta `api/`: API REST de cuentas, movimientos y transferencias protegida con JWT (ID token de Firebase). Valida el
formato, comprueba que las cuentas sean del usuario y delega la transferencia en la Cloud Function de Python.
Contrato: `api/openapi.yaml`; uso y pruebas: `api/README.md`. La app puede transferir por la API con
`--dart-define=API_BASE_URL=http://10.0.2.2:3000` (sin esa opción usa la Cloud Function directamente). Spec: `specs/014-api-node-ts/`.

## Documentación de entrega (módulos 5–8)
- Servicio de validación en Python (HU 5.1): `docs/API-PYTHON.md`.
- API Node + TypeScript y JWT (HU 6.1 y 6.2): `api/README.md`, `api/openapi.yaml`.
- IA, refactor y pruebas (HU 7.1): `docs/PROMPTS.md`, `docs/IA.md`, `docs/ASISTENTE-EVALS.md`.
- Arquitectura y diagramas de flujo: `docs/ARCHITECTURE.md`, `docs/FLUJOS.md`.
- Pipeline CI: `.github/workflows/ci.yml`. Demo: `docs/SUSTENTACION.md`.

## Flujo de ramas y versionado
- `master` protegida; trabajo en `feature/*`, `fix/*`, `chore/*` y Pull Request con CI verde.
- Commits: Conventional Commits. Versiones con tags semánticos (`v1.0.0`) y `version:` en `pubspec.yaml`.

## Seguridad (resumen)
Sin credenciales/tokens en logs · reglas Firestore "deny by default" (`firestore.rules`) ·
datos bancarios de solo lectura desde el cliente · sin CVV persistido (ver specs).
