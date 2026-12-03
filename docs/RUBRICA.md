# Mapa de evidencias vs. rúbrica del panel técnico

Estado: ✅ evidencia en el repo · 🟡 parcial · 🔴 pendiente

| Competencia (peso) | Estado | Evidencia | Pendiente |
|---|---|---|---|
| Arquitectura Mobile (4) | ✅ | Capas por feature (`data/domain/presentation`), DI con providers (sin `?? Impl()`), entidades de dominio puras (`Account`, `BankCard`, `User`) con mappers, `docs/ARCHITECTURE.md`. Feature de transferencias completa (comisiones y favoritas incluidas): `lib/features/transfers/`. Grafo sin ciclos de importación (`graphify-out/GRAPH_REPORT.md`). Cuentas y usuarios viven en `lib/features/accounts` y `lib/features/users`; `core/` queda solo con infraestructura transversal. | — |
| Manejo de Estado (3) | 🟡 | Riverpod; estados sellados en login y transferencias (`idle/loading/success/error`); freezed en dashboard; error de paginación no tumba el dashboard; `loadMoreMovements` sin `dynamic` (tipado con `maybeMap`). | Decisión consciente: se mantiene `StateNotifier` (API legacy de Riverpod 3, soportada) porque la migración a `Notifier` toca 5 notifiers y 6 pruebas; se documenta como deuda técnica. |
| UI/UX y Responsividad (2) | ✅ | Temas claro/oscuro, l10n es/en, dashboard dividido en widgets, botones sin función eliminados, formulario de transferencia con validación y estados de carga/error, aviso de comisión, cuentas favoritas (chips), movimientos filtrados según el producto del carrusel, notificación al completar una transferencia y errores del servidor traducidos a es/en (por motivo estable), asistente con IA en lenguaje natural y botones (`specs/009-notificaciones-acciones/`, `specs/010-asistente-guiado/`, `specs/013-asistente-ia-mcp/`), tema claro/oscuro/sistema configurable (`specs/012-tema-claro-oscuro/`). | — |
| Integración Backend (4) | ✅ | Firebase Auth/Firestore/FCM tras data sources y repos; Cloud Function en Python (`functions/`) con transacción atómica; `Failure` sellado + `mapToFailure` (incluye `FirebaseFunctionsException`); demostración con emuladores. Comisión calculada y movimiento `Fee` registrado en la misma transacción (`specs/006-comisiones/`). Idempotencia por clave de operación (`operationId`) guardada en la misma transacción (`specs/011-idempotencia-errores/`). Spec base: `specs/005-transferencias/`. | El despliegue real requiere plan Blaze; política TTL para `operations`. |
| Seguridad y Autenticación (3) | ✅ | Reglas Firestore "denegar por defecto" y **verificadas en el proyecto publicado con MCP**; escrituras bancarias solo desde Cloud Functions (única excepción: favoritas del propio usuario, con validación en reglas); sin CVV/PAN completo; sesión restaurada; rutas protegidas; llaves restringidas por paquete y SHA-1; HTTP sin cifrar solo en debug; números enmascarados en movimientos; sin credenciales en código ni logs. | Revisar y retirar capturas antiguas de documentación con datos sensibles. |
| Modularización y Escalabilidad (4) | 🟡 | Features + `core/`; backend aislado en `functions/`; reglas de negocio puras y testeables (`transfer_rules.py`). | Extraer paquetes por feature (monorepo/melos): fuera de alcance del curso; las features ya tienen fronteras claras. |
| Calidad de Código (4) | ✅ | `flutter analyze` sin problemas, `AppLogger`, sin `Exception(String)`, errores tipados, Conventional Commits, skill `validar-cambios`. | — (el CI ya exige `dart format` y `flutter analyze` completo). |
| Testing y Calidad (2) | 🟡 | Pruebas Flutter (use cases, repositorios, mappers, notifiers, DI, widget) + 58 pruebas pytest del backend (incluye comisiones e idempotencia); CI con cobertura (`coverage-lcov`). Cobertura medida: 50.6 % (299/591 líneas, sin archivos generados), antes de agregar favoritas; nuevas pruebas de favoritas, filtro por producto, notificaciones y 13 pruebas del asistente guiado (evals). | Subir la cobertura de vistas más allá del formulario de transferencia (`test/features/transfers/transfer_form_test.dart`). |
| DevOps y CI/CD (2) | ✅ | GitHub Actions con 3 jobs (analyze+test+cobertura, backend pytest, APK dev en `master`), Flutter fijado en 3.44.1, ramas y PR, Conventional Commits. | Releases `v1.0.0` y `v1.1.0` publicados; `v1.3.0` con asistente con IA, notificaciones, idempotencia y tema (publicar tras el merge). |
| Uso de IA (1) | ✅ | `AGENTS.md`, `CLAUDE.md`, `specs/` (SDD, specs 005–013 + constitución), Graphify (`graphify-out/`), MCP de Firebase verificado en solo lectura, skill propia `/validar-cambios`. Asistente con IA (Gemini en una Cloud Function, proveedor intercambiable) que decide qué herramienta MCP usar (`functions/bank_tools.py`, servidor `functions/mcp_server.py`), con límites, aprobación humana y evals (`docs/ASISTENTE-EVALS.md`), diseñado con los criterios del taller de agentes (defensa en capas, datos no confiables, evals). Detalle en `docs/IA.md`. | — |
| Performance (2) | 🟡 | Paginación con cursor y orden descendente (recientes primero), página de 10, índices compuestos en `firestore.indexes.json` (incluye `user_id + product_id + timestamp` para filtrar por producto). Guía de medición y tabla de resultados en `docs/PERFORMANCE.md`. | Completar la tabla de `docs/PERFORMANCE.md` con mediciones de DevTools. caché en memoria de catálogos (`catalogs_repository_impl.dart`). |
| Sustentación Técnica (4) | 🟡 | `docs/SUSTENTACION.md` con guion de demostración. | Ensayar. |

## Cómo se demuestra cada punto en vivo
1. Transferencia real con emuladores (ver README, "Demostración"), incluida una de Q 500 o más con comisión y el uso de una favorita.
2. `/validar-cambios` en Claude Code (analyze + test + pytest).
3. `graphify-out/graph.html` y `graphify query "como fluye una transferencia"`.
4. Evidencias en `docs/evidencias/`.

## Mapa de entregables por módulo (5–8)
| Módulo | Entregable | Evidencia |
|---|---|---|
| 5 · HU 5.1 | Servicio de validación en Python y su documentación | `functions/` (reglas en `transfer_rules.py`), `docs/API-PYTHON.md`, 92 pruebas pytest |
| 6 · HU 6.1 | API Node.js + TypeScript con endpoints documentados | `api/`, `api/openapi.yaml`, `api/README.md`, `specs/014-api-node-ts/`; la app transfiere por la API con `--dart-define=API_BASE_URL` |
| 6 · HU 6.2 | Middleware de autenticación JWT | `api/src/auth.ts` y `api/test/auth.test.ts` |
| 7 · HU 7.1 | Tests unitarios y de widgets; documento de prompts | `test/`, `api/test/`, `docs/PROMPTS.md` |
| 8 | Proyecto end-to-end, arquitectura, diagramas, CI y demo | `README.md`, `docs/ARCHITECTURE.md`, `docs/FLUJOS.md`, `.github/workflows/ci.yml`, `docs/SUSTENTACION.md` (el video se graba al final) |
