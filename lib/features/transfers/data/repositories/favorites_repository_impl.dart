import 'package:bank_app/core/errors/error_mapper.dart';
import 'package:bank_app/features/transfers/data/data_sources/firebase_favorites_data_source.dart';
import 'package:bank_app/features/transfers/domain/entities/favorite_account.dart';
import 'package:bank_app/features/transfers/domain/repositories/favorites_repository.dart';

class FavoritesRepositoryImpl implements FavoritesRepository {
  FavoritesRepositoryImpl({required FirebaseFavoritesDataSource dataSource})
    : _dataSource = dataSource;

  final FirebaseFavoritesDataSource _dataSource;

  @override
  Future<List<FavoriteAccount>> getFavorites(String userId) async {
    try {
      final rows = await _dataSource.getFavorites(userId);
      return rows
          .map(
            (row) => FavoriteAccount(
              alias: row['alias'] as String? ?? '',
              accountNumber: row['account_number'] as String? ?? '',
            ),
          )
          .where((favorite) => favorite.accountNumber.isNotEmpty)
          .toList();
    } catch (e) {
      throw mapToFailure(e, context: 'cargar favoritas');
    }
  }

  @override
  Future<void> saveFavorite(String userId, FavoriteAccount favorite) async {
    try {
      await _dataSource.saveFavorite(
        userId,
        alias: favorite.alias,
        accountNumber: favorite.accountNumber,
      );
    } catch (e) {
      throw mapToFailure(e, context: 'guardar favorita');
    }
  }

  @override
  Future<void> removeFavorite(String userId, String accountNumber) async {
    try {
      await _dataSource.removeFavorite(userId, accountNumber);
    } catch (e) {
      throw mapToFailure(e, context: 'eliminar favorita');
    }
  }
}
