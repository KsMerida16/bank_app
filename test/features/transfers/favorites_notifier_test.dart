import 'package:bank_app/core/errors/failures.dart';
import 'package:bank_app/features/transfers/domain/entities/favorite_account.dart';
import 'package:bank_app/features/transfers/domain/use_cases/get_favorites_use_case.dart';
import 'package:bank_app/features/transfers/domain/use_cases/remove_favorite_use_case.dart';
import 'package:bank_app/features/transfers/domain/use_cases/save_favorite_use_case.dart';
import 'package:bank_app/features/transfers/presentation/state/favorites_notifier.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockGet extends Mock implements GetFavoritesUseCase {}

class _MockSave extends Mock implements SaveFavoriteUseCase {}

class _MockRemove extends Mock implements RemoveFavoriteUseCase {}

void main() {
  const carlos = FavoriteAccount(alias: 'Carlos', accountNumber: '10100001112');
  const beto = FavoriteAccount(alias: 'beto', accountNumber: '20100002223');

  late _MockGet getFavorites;
  late _MockSave saveFavorite;
  late _MockRemove removeFavorite;
  late FavoritesNotifier notifier;

  setUp(() {
    getFavorites = _MockGet();
    saveFavorite = _MockSave();
    removeFavorite = _MockRemove();
    notifier = FavoritesNotifier(
      userId: 'uid1',
      getFavorites: getFavorites,
      saveFavorite: saveFavorite,
      removeFavorite: removeFavorite,
    );
  });

  test('load carga las favoritas', () async {
    when(() => getFavorites('uid1')).thenAnswer((_) async => [carlos]);

    await notifier.load();

    expect(notifier.state.items, [carlos]);
    expect(notifier.state.error, isNull);
  });

  test('load con error conserva la lista y expone el mensaje', () async {
    when(
      () => getFavorites('uid1'),
    ).thenThrow(const ValidationFailure('fallo'));

    await notifier.load();

    expect(notifier.state.items, isEmpty);
    expect(notifier.state.error, isNotNull);
  });

  test('add guarda, ordena por alias y reemplaza el mismo número', () async {
    when(() => getFavorites('uid1')).thenAnswer((_) async => [carlos]);
    await notifier.load();
    when(
      () => saveFavorite(
        'uid1',
        alias: any(named: 'alias'),
        accountNumber: any(named: 'accountNumber'),
      ),
    ).thenAnswer((_) async => beto);

    final ok = await notifier.add('beto', '20100002223');

    expect(ok, isTrue);
    expect(notifier.state.items, [beto, carlos]);

    when(
      () => saveFavorite(
        'uid1',
        alias: any(named: 'alias'),
        accountNumber: any(named: 'accountNumber'),
      ),
    ).thenAnswer(
      (_) async => const FavoriteAccount(
        alias: 'Carlitos',
        accountNumber: '10100001112',
      ),
    );
    await notifier.add('Carlitos', '10100001112');

    expect(notifier.state.items.length, 2);
    expect(
      notifier.state.items.map((f) => f.alias),
      containsAll(['beto', 'Carlitos']),
    );
  });

  test('add con fallo devuelve false y deja el error', () async {
    when(
      () => saveFavorite(
        'uid1',
        alias: any(named: 'alias'),
        accountNumber: any(named: 'accountNumber'),
      ),
    ).thenThrow(const ValidationFailure('Alias inválido'));

    final ok = await notifier.add('', '10100001112');

    expect(ok, isFalse);
    expect(notifier.state.items, isEmpty);
    expect(notifier.state.error, 'Alias inválido');
  });

  test('remove elimina la favorita de la lista', () async {
    when(() => getFavorites('uid1')).thenAnswer((_) async => [carlos, beto]);
    await notifier.load();
    when(() => removeFavorite('uid1', '10100001112')).thenAnswer((_) async {});

    final ok = await notifier.remove('10100001112');

    expect(ok, isTrue);
    expect(notifier.state.items, [beto]);
  });
}
