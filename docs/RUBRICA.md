# Mapa de evidencias vs. rúbrica del panel técnico

Estado: ✅ evidencia en el repo · 🟡 parcial · 🔴 pendiente

| Competencia (peso) | Estado | Evidencia | Pendiente |
|---|---|---|---|
| Arquitectura Mobile (4) | ✅ | Capas por feature (`data/domain/presentation`), DI con providers (sin `?? Impl()`), entidades de dominio puras (`Account`, `BankCard`, `User`) con mappers, `docs/ARCHITECTURE.md`. Feature de transferencias completa (comisiones y favoritas incluidas): `lib/features/transfers/`. Grafo sin ciclos de importación (`graphify-out/GRAPH_REPORT.md`). | Mover `core/accounts` y `core/users` a features o paquetes. |
| Manejo de Estado (3) | 🟡 | Riverpod; estados sellados en login y transferencias (`idle/loading/success/error`); freezed en dashboard; error de paginación no tumba el dashboard. | Migrar `StateNotifier` a `Notifier`; quitar `as dynamic` en `loadMoreMovements`. |
| UI/UX y Responsividad (2) | 🟡 | Temas claro/oscuro, l10n es/en, dashboard dividido en widgets, botones sin función eliminados, formulario de transferencia con validación y estados de carga/error, aviso de comisión, cuentas favoritas (chips) y movimientos filtrados según el producto del carrusel. | `themeMode` configurable; mensajes del servidor traducidos. |
| Integración Backend (4) | ✅ | Firebase Auth/Firestore/FCM tras data sources y repos; Cloud Function en Python (`functions/`) con transacción atómica; `Failure` sellado + `mapToFailure` (incluye `FirebaseFunctionsException`); demostración con emuladores. Comisión calculada y movimiento `Fee` registrado en la misma transacción (`specs/006-comisiones/`). Spec base: `specs/005-transferencias/`. | Idempotencia por clave de operación; despliegue real requiere plan Blaze. |
| Seguridad y Autenticación (3) | ✅ | Reglas Firestore "denegar por defecto" y **verificadas en el proyecto publicado con MCP**; escrituras bancarias solo desde Cloud Functions (única excepción: favoritas del propio usuario, con validación en reglas); sin CVV/PAN completo; sesión restaurada; rutas protegidas; llaves restringidas por paquete y SHA-1; HTTP sin cifrar solo en debug; números enmascarados en movimientos; sin credenciales en código ni logs. | Revisar y retirar capturas antiguas de documentación con datos sensibles. |
| Modularización y Escalabilidad (4) | 🟡 | Features + `core/`; backend aislado en `functions/`; reglas de negocio puras y testeables (`transfer_rules.py`). | Extraer paquetes por feature (monorepo/melos). |
| Calidad de Código (4) | ✅ | `flutter analyze` sin problemas, `AppLogger`, sin `Exception(String)`, errores tipados, Conventional Commits, skill `validar-cambios`. | Formatear todo con `dart format` y endurecer el CI. |
| Testing y Calidad (2) | 🟡 | 47 pruebas Flutter (use cases, repositorios, mappers, notifiers, DI, widget) + 41 pruebas pytest del backend (incluye comisiones); CI con cobertura (`coverage-lcov`). Cobertura medida: 50.6 % (299/591 líneas, sin archivos generados), antes de agregar favoritas; nuevas pruebas de favoritas y filtro por producto. | Subir la cobertura cubriendo vistas (widget test del formulario de transferencia). |
| DevOps y CI/CD (2) | ✅ | GitHub Actions con 3 jobs (analyze+test+cobertura, backend pytest, APK dev en `master`), Flutter fijado en 3.44.1, ramas y PR, Conventional Commits. | Release `v1.0.0` publicado; falta `v1.1.0` con comisiones, filtro y favoritas. |
| Uso de IA (1) | ✅ | `AGENTS.md`, `CLAUDE.md`, `specs/` (SDD, specs 005–008 + constitución), Graphify (`graphify-out/`), MCP de Firebase verificado en solo lectura, skill propia `/validar-cambios`. Detalle en `docs/IA.md`. | — |
| Performance (2) | 🟡 | Paginación con cursor y orden descendente (recientes primero), página de 10, índices compuestos en `firestore.indexes.json` (incluye `user_id + product_id + timestamp` para filtrar por producto). | Medir con DevTools y documentarlo; caché de catálogos. |
| Sustentación Técnica (4) | 🟡 | `docs/SUSTENTACION.md` con guion de demostración. | Ensayar. |

## Cómo se demuestra cada punto en vivo
1. Transferencia real con emuladores (ver README, "Demostración"), incluida una de Q 500 o más con comisión y el uso de una favorita.
2. `/validar-cambios` en Claude Code (analyze + test + pytest).
3. `graphify-out/graph.html` y `graphify query "como fluye una transferencia"`.
4. Evidencias en `docs/evidencias/`.