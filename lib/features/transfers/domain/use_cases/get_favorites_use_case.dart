import 'package:bank_app/features/transfers/domain/entities/favorite_account.dart';
import 'package:bank_app/features/transfers/domain/repositories/favorites_repository.dart';

class GetFavoritesUseCase {
  const GetFavoritesUseCase({required this.repository});

  final FavoritesRepository repository;

  Future<List<FavoriteAccount>> call(String userId) =>
      repository.getFavorites(userId);
}
