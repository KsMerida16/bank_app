# 014 — API en Node.js + TypeScript con JWT

## Contexto
La app consume Firebase y Cloud Functions (Python). El módulo 6 pide una API backend en Node.js + TypeScript para
cuentas y transferencias, protegida con JWT.

## Requisitos
- R1. `GET /accounts` devuelve solo las cuentas del usuario autenticado.
- R2. `GET /accounts/:number/movements` devuelve movimientos paginados (límite 1–50, cursor por `timestamp`) solo de
  cuentas propias; una cuenta ajena responde 404.
- R3. `POST /transfers` valida el formato y delega en la Cloud Function `transfer_funds`; no duplica reglas de negocio
  (comisiones, saldo, idempotencia siguen en un solo lugar).
- R4. Todos los endpoints, salvo `/health`, exigen `Authorization: Bearer <JWT>` (ID token de Firebase). Sin token o
  con token inválido: 401, sin ejecutar el endpoint.
- R5. El `uid` sale del token; nunca del cuerpo ni de la URL.
- R6. Errores con formato único `{error: {message, reason}}` y sin detalles internos.
- R7. Contrato documentado en `api/openapi.yaml` y `api/README.md`.

- R8. La app Flutter puede transferir a través de la API (`--dart-define=API_BASE_URL=...`); sin esa opción usa la Cloud
  Function directamente. Los errores de la API se traducen a `Failure` con su `reason` para mostrarlos en es/en.

## Criterios de aceptación
- Sin token → 401; token inválido → 401; esquema distinto de Bearer → 401.
- Transferir desde una cuenta ajena → 403 y la función de transferencia no se llama.
- Cuerpo inválido (monto ≤ 0, más de 2 decimales, cuenta mal formada, nota larga, `operationId` corto) → 400.
- Los errores del servicio Python se traducen a HTTP (UNAUTHENTICATED 401, PERMISSION_DENIED 403, NOT_FOUND 404,
  INVALID_ARGUMENT y FAILED_PRECONDITION 400, ALREADY_EXISTS 409, otros 502).

## Decisiones
- Dependencias inyectadas (`TokenVerifier`, `BankData`, `TransferGateway`) para probar sin emuladores.
- Se reenvía el mismo JWT a la Cloud Function: así `req.auth.uid` es el del usuario real y las reglas se mantienen.
- Solo lectura desde la API; toda escritura pasa por `transfer_funds`.

## Pruebas
`api/test/` (41 pruebas, jest + supertest): `npm test`.

## CI
Job `api` (agregar en `.github/workflows/ci.yml`):
```yaml
  api:
    name: API Node (typecheck & test)
    runs-on: ubuntu-latest
    defaults:
      run:
        working-directory: api
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: "22"
          cache: npm
          cache-dependency-path: api/package-lock.json
      - run: npm ci
      - run: npm run typecheck
      - run: npm test
```
