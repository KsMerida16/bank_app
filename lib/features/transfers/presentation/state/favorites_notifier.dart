import 'package:bank_app/core/di/core_providers.dart';
import 'package:bank_app/core/errors/error_mapper.dart';
import 'package:bank_app/core/logging/app_logger.dart';
import 'package:bank_app/features/transfers/di/transfers_providers.dart';
import 'package:bank_app/features/transfers/domain/entities/favorite_account.dart';
import 'package:bank_app/features/transfers/domain/use_cases/get_favorites_use_case.dart';
import 'package:bank_app/features/transfers/domain/use_cases/remove_favorite_use_case.dart';
import 'package:bank_app/features/transfers/domain/use_cases/save_favorite_use_case.dart';
import 'package:flutter_riverpod/legacy.dart';

class FavoritesState {
  const FavoritesState({this.items = const [], this.error});

  final List<FavoriteAccount> items;
  final String? error;
}

final favoritesNotifierProvider =
    StateNotifierProvider.autoDispose<FavoritesNotifier, FavoritesState>((ref) {
      final notifier = FavoritesNotifier(
        userId: ref.watch(firebaseAuthProvider).currentUser?.uid ?? '',
        getFavorites: ref.watch(getFavoritesUseCaseProvider),
        saveFavorite: ref.watch(saveFavoriteUseCaseProvider),
        removeFavorite: ref.watch(removeFavoriteUseCaseProvider),
      );
      notifier.load();
      return notifier;
    });

class FavoritesNotifier extends StateNotifier<FavoritesState> {
  FavoritesNotifier({
    required String userId,
    required GetFavoritesUseCase getFavorites,
    required SaveFavoriteUseCase saveFavorite,
    required RemoveFavoriteUseCase removeFavorite,
  }) : _userId = userId,
       _getFavorites = getFavorites,
       _saveFavorite = saveFavorite,
       _removeFavorite = removeFavorite,
       super(const FavoritesState());

  final String _userId;
  final GetFavoritesUseCase _getFavorites;
  final SaveFavoriteUseCase _saveFavorite;
  final RemoveFavoriteUseCase _removeFavorite;

  Future<void> load() async {
    if (_userId.isEmpty) return;
    try {
      final items = await _getFavorites(_userId);
      if (!mounted) return;
      state = FavoritesState(items: items);
    } catch (e, st) {
      AppLogger.error('No se pudieron cargar las favoritas', e, st);
      if (!mounted) return;
      state = FavoritesState(
        items: state.items,
        error: mapToFailure(e).message,
      );
    }
  }

  /// Guarda una favorita. Devuelve `false` si falló (el mensaje queda en
  /// `state.error`).
  Future<bool> add(String alias, String accountNumber) async {
    try {
      final saved = await _saveFavorite(
        _userId,
        alias: alias,
        accountNumber: accountNumber,
      );
      if (!mounted) return true;
      final items = [
        ...state.items.where((f) => f.accountNumber != saved.accountNumber),
        saved,
      ]..sort((a, b) => a.alias.toLowerCase().compareTo(b.alias.toLowerCase()));
      state = FavoritesState(items: items);
      return true;
    } catch (e, st) {
      AppLogger.error('No se pudo guardar la favorita', e, st);
      if (!mounted) return false;
      state = FavoritesState(
        items: state.items,
        error: mapToFailure(e).message,
      );
      return false;
    }
  }

  Future<bool> remove(String accountNumber) async {
    try {
      await _removeFavorite(_userId, accountNumber);
      if (!mounted) return true;
      state = FavoritesState(
        items: state.items
            .where((f) => f.accountNumber != accountNumber)
            .toList(),
      );
      return true;
    } catch (e, st) {
      AppLogger.error('No se pudo eliminar la favorita', e, st);
      if (!mounted) return false;
      state = FavoritesState(
        items: state.items,
        error: mapToFailure(e).message,
      );
      return false;
    }
  }
}
