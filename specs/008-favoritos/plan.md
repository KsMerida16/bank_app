# Plan 008 — Favoritas

Feature `transfers` (Clean Architecture, sin importar otras features):
- domain: `FavoriteAccount`, `FavoritesRepository`, casos de uso `GetFavorites`, `SaveFavorite` (validación), `RemoveFavorite`.
- data: `FirebaseFavoritesDataSource` (`users/{uid}/favorites`, orden por alias, `mapToFailure`) y `FavoritesRepositoryImpl`.
- presentation: `FavoritesNotifier` (autoDispose, carga al crear) y cambios en `transfer_view.dart` (estrella, chips, diálogo de alias).
- DI: providers en `transfers_providers.dart`; constante `AppFirebaseCollections.favorites`.
- l10n es/en: favorites, saveAsFavorite, favoriteAliasHint, favoriteSave, favoriteSaved, favoriteRemoved, invalidAlias.
- `firestore.rules`: subcolección con validación; `tools/seed/seed.js`: favorita demo "Carlos" para Ana.
- Pruebas: `save_favorite_use_case_test.dart`, `favorites_notifier_test.dart`.
