# Arquitectura

```
lib/
├── core/            # transversal: errores, red, logging, navegación, entornos, notificaciones, catálogos
├── features/
│   ├── accounts/  users/             # dominios base (data/domain), usados por dashboard y transferencias
│   ├── auth/  dashboard/  notifications/  settings/  history/  transfers/
│   │   ├── data/          # data sources (Firebase), models (freezed/json), repository impl
│   │   ├── domain/        # entities, repository (interfaces), use cases
│   │   └── presentation/  # state (Riverpod), views, widgets
├── l10n/  theme/  widgets/
```

## Regla de dependencias
`presentation → domain ← data`. El dominio no conoce Flutter/Firebase/Dio. Los features no se importan entre sí,
salvo los dominios base `accounts` y `users`; la infraestructura transversal vive en `core/`.

## Flujo de una petición (movimientos)
UI (`dashboard_view`) → `DashboardNotifier` → `GetMovsByPageUseCase` → `MovementsRepository` (interfaz) →
`MovementsRepositoryImpl` → `FirebaseMovementsDataSource` → Firestore.

## Backends (fuera de `lib/`)
- `functions/` — Cloud Functions en Python: reglas de negocio, transferencias atómicas y asistente con IA
  (`docs/API-PYTHON.md`).
- `api/` — API REST en Node.js + TypeScript con JWT; delega las transferencias en `functions/` (`api/README.md`).
- Diagramas de flujo: `docs/FLUJOS.md`.

## Cómo agregar un feature sin afectar a otros
1. Crear `specs/NNN-feature/` (spec, plan, tasks).
2. Crear `lib/features/<feature>/{data,domain,presentation}`.
3. Registrar la ruta en `core/navigation/router.dart`.
4. Tests en `test/features/<feature>/`.

## Fronteras entre capas y features (verificadas por una prueba)
`test/architecture/layer_boundaries_test.dart` lee los `import` de `lib/` y falla si se rompe alguna regla:

| Regla | Por qué |
|---|---|
| `domain` no importa `data` ni `presentation` | El dominio no conoce cómo se guardan ni se muestran los datos |
| `domain` no usa Flutter, Riverpod, Firebase ni Dio | El dominio se prueba en Dart puro |
| `data` no importa `presentation` | Las capas dependen hacia adentro |
| `presentation` no usa Firebase ni Dio directamente | Todo pasa por providers y casos de uso |
| Una feature solo toca `data` o `presentation` de otra por enlaces documentados: `auth→users`, `dashboard→auth`, `transfers→dashboard` | Un acoplamiento nuevo hace fallar la prueba y obliga a justificarlo aquí |

`core/di` y `core/navigation` son la raíz de composición: ahí sí se conocen todas las features.

## Escalar a equipos grandes
Cada feature puede extraerse a un paquete (`packages/<feature>`) con su propio `pubspec`, enlazados por
workspace de Dart/melos (monorepo). `core` pasaría a `packages/core`. La prueba de fronteras es el paso previo:
si pasa, las dependencias ya apuntan hacia adentro y la extracción no encuentra ciclos. No se hizo ahora porque
mover paquetes cambia todos los imports y no aporta a la demostración.

## Inyección de dependencias (Riverpod como composition root)
Los providers viven en `core/di/core_providers.dart`, `features/auth/di/auth_providers.dart` y
`features/dashboard/di/dashboard_providers.dart`. Ninguna clase de `domain` instancia implementaciones:
todo llega por constructor (`required`). En tests se sobreescribe cualquier eslabón:

```dart
ProviderContainer(overrides: [authenticationRepositoryProvider.overrideWithValue(mockRepo)]);
```
Infraestructura (`firebaseAuthProvider`, `firestoreProvider`) es el único punto que toca `FirebaseAuth.instance`
y `FirebaseFirestore.instance`.

## Manejo de errores
`core/errors/failures.dart` define una jerarquía sellada (`AuthFailure`, `NetworkFailure`, `PermissionFailure`,
`NotFoundFailure`, `ServerFailure`, `UnknownFailure`). `mapToFailure()` (`core/errors/error_mapper.dart`) traduce
excepciones de Firebase/Dio en la capa data; domain y presentation solo ven `Failure`.

## Deuda técnica conocida (honesta)
- Los notifiers usan `StateNotifier` (paquete `riverpod/legacy`, soportado en Riverpod 3); migrar a `Notifier`/`AsyncNotifier` toca 6 clases y sus pruebas.
- `dashboard_screen.dart` no lo usa ninguna ruta; eliminarlo (`git rm`).
- `get_it` está en el pubspec sin uso; eliminarlo (`flutter pub remove get_it`).
- Los enlaces entre features (`transfers→dashboard`) pasan por el estado del dashboard; con paquetes se resolvería con una interfaz en `core`.
- Las notificaciones push no guardan el token por usuario (`specs/003-notificaciones-push/`).
