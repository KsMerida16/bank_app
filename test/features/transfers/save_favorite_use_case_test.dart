import 'package:bank_app/core/errors/failures.dart';
import 'package:bank_app/features/transfers/domain/entities/favorite_account.dart';
import 'package:bank_app/features/transfers/domain/repositories/favorites_repository.dart';
import 'package:bank_app/features/transfers/domain/use_cases/save_favorite_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepository extends Mock implements FavoritesRepository {}

void main() {
  late _MockRepository repository;
  late SaveFavoriteUseCase useCase;

  setUp(() {
    repository = _MockRepository();
    useCase = SaveFavoriteUseCase(repository: repository);
    registerFallbackValue(
      const FavoriteAccount(alias: 'x', accountNumber: '123456'),
    );
    when(() => repository.saveFavorite(any(), any())).thenAnswer((_) async {});
  });

  test('normaliza (trim) y guarda la favorita', () async {
    final result = await useCase(
      'uid1',
      alias: '  Carlos  ',
      accountNumber: ' 10100001112 ',
    );

    expect(result.alias, 'Carlos');
    expect(result.accountNumber, '10100001112');
    verify(() => repository.saveFavorite('uid1', result)).called(1);
  });

  test('alias vacío -> ValidationFailure sin tocar el repositorio', () async {
    expect(
      () => useCase('uid1', alias: '   ', accountNumber: '10100001112'),
      throwsA(isA<ValidationFailure>()),
    );
    verifyNever(() => repository.saveFavorite(any(), any()));
  });

  test('alias de más de 30 caracteres -> ValidationFailure', () async {
    expect(
      () => useCase('uid1', alias: 'a' * 31, accountNumber: '10100001112'),
      throwsA(isA<ValidationFailure>()),
    );
    verifyNever(() => repository.saveFavorite(any(), any()));
  });

  test('número de cuenta inválido -> ValidationFailure', () async {
    for (final bad in ['abc', '12345', '1' * 21, '12 34 56']) {
      expect(
        () => useCase('uid1', alias: 'Carlos', accountNumber: bad),
        throwsA(isA<ValidationFailure>()),
      );
    }
    verifyNever(() => repository.saveFavorite(any(), any()));
  });
}
