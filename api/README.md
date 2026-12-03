# API de BankPick (Node.js + TypeScript)

API REST que consume la app (HU 6.1) y está protegida con JWT (HU 6.2). Complementa a las Cloud Functions de
Python: **no duplica las reglas de negocio**; valida el formato, comprueba la propiedad de las cuentas y delega
la transferencia en `transfer_funds` (comisiones, saldo, idempotencia).

```
Cliente ──JWT──▶ API Node/TS ──┬─ lee cuentas y movimientos ─▶ Firestore
                               └─ POST transfer_funds (JWT) ─▶ Cloud Function Python
```

## Endpoints
Contrato completo en [`openapi.yaml`](openapi.yaml).

| Método y ruta | Auth | Descripción |
|---|---|---|
| `GET /health` | No | Estado del servicio |
| `GET /accounts` | JWT | Cuentas del usuario autenticado |
| `GET /accounts/:number/movements?limit=10&cursor=` | JWT | Movimientos de una cuenta propia, paginados (más recientes primero) |
| `POST /transfers` | JWT | Transferir desde una cuenta propia |

Errores con formato único: `{"error": {"message": "...", "reason": "invalid_amount"}}`.

## Autenticación (HU 6.2)
`src/auth.ts` es el middleware: exige `Authorization: Bearer <JWT>`; el JWT es el **ID token de Firebase Auth**,
verificado con `firebase-admin` (`verifyIdToken`: firma, emisor, vencimiento). Sin token o con token inválido
responde `401` sin ejecutar el endpoint. El `uid` sale del token, nunca del cuerpo ni de la URL.

Medidas adicionales: solo se consultan cuentas propias (`404` si no lo son), solo se transfiere desde cuentas
propias (`403`), el cuerpo se valida (monto, decimales, número de cuenta, nota, `operationId`), límite de 10 KB
por petición, sin cabecera `X-Powered-By` y errores internos sin detalles.

## Ejecutar con emuladores
Requisitos: Node 20+ y los emuladores corriendo (ver README principal) con el seed cargado.

```powershell
cd api
npm install
Copy-Item .env.example .env      # solo como referencia; PowerShell no lo lee solo
$env:GCLOUD_PROJECT="bankpick-dev"
$env:FIREBASE_AUTH_EMULATOR_HOST="127.0.0.1:9099"
$env:FIRESTORE_EMULATOR_HOST="127.0.0.1:8085"
$env:FUNCTIONS_BASE_URL="http://127.0.0.1:5001"
npm run dev
```

Obtener un JWT de prueba (usuario demo del seed, emulador de Auth) y llamar a la API:

```powershell
$login = Invoke-RestMethod -Method Post `
  -Uri "http://127.0.0.1:9099/identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=fake" `
  -ContentType "application/json" `
  -Body (@{ email="ana.demo@example.com"; password=$env:SEED_PASSWORD; returnSecureToken=$true } | ConvertTo-Json)
$h = @{ Authorization = "Bearer $($login.idToken)" }

Invoke-RestMethod http://localhost:3000/accounts -Headers $h
Invoke-RestMethod "http://localhost:3000/accounts/10000001111/movements?limit=5" -Headers $h
Invoke-RestMethod -Method Post http://localhost:3000/transfers -Headers $h -ContentType "application/json" `
  -Body (@{ fromAccountNumber="10000001111"; toAccountNumber="10100001112"; amount=100; operationId="demo-operacion-0001" } | ConvertTo-Json)
Invoke-RestMethod http://localhost:3000/accounts    # sin token -> 401
```

No pongas contraseñas ni tokens en el código ni en el repositorio.

## Usarla desde la app
La app Flutter puede transferir a través de esta API. Se activa al ejecutar con la dirección de la API; sin ella, la app
usa la Cloud Function directamente (comportamiento por defecto):

```powershell
flutter run -t lib/main_dev.dart --dart-define=USE_EMULATOR=true --dart-define=API_BASE_URL=http://10.0.2.2:3000
```

`10.0.2.2` es la dirección de tu PC vista desde el emulador de Android (en un celular físico, usa la IP de tu PC).
La app envía el ID token del usuario en `Authorization: Bearer` y traduce los errores de la API a mensajes en es/en.

## Pruebas
```powershell
npm run typecheck
npm test
```
41 pruebas con `jest` + `supertest`, sin emuladores: autenticación (sin token, token inválido, esquema distinto),
propiedad de cuentas, validación del cuerpo, propagación de errores del servicio Python y traducción del
protocolo callable. Se ejecutan también en CI (job `api`).

## Estructura
- `src/app.ts` — rutas y manejo central de errores (dependencias inyectadas).
- `src/auth.ts` — middleware JWT.
- `src/validation.ts` — validación de entradas.
- `src/gateways.ts` — Firebase (verificación de token, Firestore) y llamada a la Cloud Function.
- `src/server.ts` — arranque.
- `test/` — pruebas.
