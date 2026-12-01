import 'package:bank_app/features/transfers/domain/entities/favorite_account.dart';

abstract class FavoritesRepository {
  Future<List<FavoriteAccount>> getFavorites(String userId);
  Future<void> saveFavorite(String userId, FavoriteAccount favorite);
  Future<void> removeFavorite(String userId, String accountNumber);
}
