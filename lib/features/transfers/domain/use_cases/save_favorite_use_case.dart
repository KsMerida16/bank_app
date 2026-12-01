import 'package:bank_app/core/errors/failures.dart';
import 'package:bank_app/features/transfers/domain/entities/favorite_account.dart';
import 'package:bank_app/features/transfers/domain/repositories/favorites_repository.dart';

class SaveFavoriteUseCase {
  const SaveFavoriteUseCase({required this.repository});

  static const maxAliasLength = 30;
  static final _accountPattern = RegExp(r'^[0-9]{6,20}$');

  final FavoritesRepository repository;

  /// Valida y guarda la favorita. Devuelve la favorita ya normalizada.
  Future<FavoriteAccount> call(
    String userId, {
    required String alias,
    required String accountNumber,
  }) async {
    final cleanAlias = alias.trim();
    final cleanNumber = accountNumber.trim();

    if (cleanAlias.isEmpty || cleanAlias.length > maxAliasLength) {
      throw const ValidationFailure(
        'El alias es obligatorio y puede tener hasta 30 caracteres.',
      );
    }
    if (!_accountPattern.hasMatch(cleanNumber)) {
      throw const ValidationFailure(
        'El número de cuenta debe tener entre 6 y 20 dígitos.',
      );
    }

    final favorite = FavoriteAccount(
      alias: cleanAlias,
      accountNumber: cleanNumber,
    );
    await repository.saveFavorite(userId, favorite);
    return favorite;
  }
}
