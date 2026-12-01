import 'package:bank_app/features/transfers/domain/repositories/favorites_repository.dart';

class RemoveFavoriteUseCase {
  const RemoveFavoriteUseCase({required this.repository});

  final FavoritesRepository repository;

  Future<void> call(String userId, String accountNumber) =>
      repository.removeFavorite(userId, accountNumber);
}
