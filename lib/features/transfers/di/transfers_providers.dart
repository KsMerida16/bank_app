import 'package:bank_app/core/di/core_providers.dart';
import 'package:bank_app/features/transfers/data/data_sources/assistant_functions_data_source.dart';
import 'package:bank_app/features/transfers/data/data_sources/firebase_favorites_data_source.dart';
import 'package:bank_app/features/transfers/data/data_sources/transfers_functions_data_source.dart';
import 'package:bank_app/features/transfers/data/repositories/favorites_repository_impl.dart';
import 'package:bank_app/features/transfers/data/repositories/transfers_repository_impl.dart';
import 'package:bank_app/features/transfers/domain/assistant/assistant_models.dart';
import 'package:bank_app/features/transfers/domain/repositories/favorites_repository.dart';
import 'package:bank_app/features/transfers/domain/repositories/transfers_repository.dart';
import 'package:bank_app/features/transfers/domain/use_cases/get_favorites_use_case.dart';
import 'package:bank_app/features/transfers/domain/use_cases/remove_favorite_use_case.dart';
import 'package:bank_app/features/transfers/domain/use_cases/save_favorite_use_case.dart';
import 'package:bank_app/features/transfers/domain/use_cases/transfer_funds_use_case.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final transfersRepositoryProvider = Provider<TransfersRepository>(
  (ref) => TransfersRepositoryImpl(
    dataSource: TransfersFunctionsDataSource(
      functions: ref.watch(firebaseFunctionsProvider),
    ),
  ),
);

final transferFundsUseCaseProvider = Provider<TransferFundsUseCase>(
  (ref) =>
      TransferFundsUseCase(repository: ref.watch(transfersRepositoryProvider)),
);

// ── Favoritas ───────────────────────────────────────────────────────────────
final favoritesRepositoryProvider = Provider<FavoritesRepository>(
  (ref) => FavoritesRepositoryImpl(
    dataSource: FirebaseFavoritesDataSource(
      firestore: ref.watch(firestoreProvider),
    ),
  ),
);

final getFavoritesUseCaseProvider = Provider<GetFavoritesUseCase>(
  (ref) =>
      GetFavoritesUseCase(repository: ref.watch(favoritesRepositoryProvider)),
);

final saveFavoriteUseCaseProvider = Provider<SaveFavoriteUseCase>(
  (ref) =>
      SaveFavoriteUseCase(repository: ref.watch(favoritesRepositoryProvider)),
);

final removeFavoriteUseCaseProvider = Provider<RemoveFavoriteUseCase>(
  (ref) =>
      RemoveFavoriteUseCase(repository: ref.watch(favoritesRepositoryProvider)),
);

// ── Asistente con IA ────────────────────────────────────────────────────────
final assistantAiProvider = Provider<AskAssistant>((ref) {
  final dataSource = AssistantFunctionsDataSource(
    functions: ref.watch(firebaseFunctionsProvider),
  );
  return dataSource.chat;
});
