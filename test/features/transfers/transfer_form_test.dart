import 'package:bank_app/features/accounts/domain/entities/account.dart';
import 'package:bank_app/features/accounts/domain/use_cases/get_accounts_use_case.dart';
import 'package:bank_app/features/accounts/domain/use_cases/get_cards_use_case.dart';
import 'package:bank_app/core/errors/failures.dart';
import 'package:bank_app/features/users/domain/entities/user.dart';
import 'package:bank_app/features/users/domain/use_cases/get_user_use_case.dart';
import 'package:bank_app/features/dashboard/domain/use_cases/get_movs_by_page_use_case.dart';
import 'package:bank_app/features/dashboard/presentation/state/dashboard_notifier.dart';
import 'package:bank_app/features/dashboard/presentation/state/dashboard_state.dart';
import 'package:bank_app/features/transfers/domain/entities/transfer_request.dart';
import 'package:bank_app/features/transfers/domain/use_cases/get_favorites_use_case.dart';
import 'package:bank_app/features/transfers/domain/use_cases/remove_favorite_use_case.dart';
import 'package:bank_app/features/transfers/domain/use_cases/save_favorite_use_case.dart';
import 'package:bank_app/features/transfers/domain/use_cases/transfer_funds_use_case.dart';
import 'package:bank_app/features/transfers/presentation/state/favorites_notifier.dart';
import 'package:bank_app/features/transfers/presentation/state/transfer_notifier.dart';
import 'package:bank_app/features/transfers/presentation/views/transfer_view.dart';
import 'package:bank_app/l10n/app_localizations.dart';
import 'package:bank_app/theme/colors_scope.dart';
import 'package:bank_app/theme/dark_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockTransfer extends Mock implements TransferFundsUseCase {}

class _MockUser extends Mock implements GetUserUseCase {}

class _MockAccounts extends Mock implements GetAccountsUseCase {}

class _MockCards extends Mock implements GetCardsUseCase {}

class _MockMovs extends Mock implements GetMovsByPageUseCase {}

class _MockGetFav extends Mock implements GetFavoritesUseCase {}

class _MockSaveFav extends Mock implements SaveFavoriteUseCase {}

class _MockRemoveFav extends Mock implements RemoveFavoriteUseCase {}

/// Dashboard ya cargado con una cuenta, sin tocar el backend.
class _LoadedDashboard extends DashboardNotifier {
  _LoadedDashboard()
    : super(
        getUserUseCase: _MockUser(),
        getAccountsUseCase: _MockAccounts(),
        getCardsUseCase: _MockCards(),
        getMovementsUseCase: _MockMovs(),
      ) {
    state = DashboardState.loaded(
      user: const User(email: 'a@b.com', name: 'Ana', surname: 'Pérez'),
      accounts: const [
        Account(
          accountUserId: 'uid1',
          accountNumber: '1000001111',
          accountType: 'Monetaria',
          accountBalance: 1000,
        ),
      ],
      cards: const [],
      movements: const [],
      hasMoreMovements: false,
      isLoadingMoreMovements: false,
      lastMovementTimestamp: null,
    );
  }
}

void main() {
  late _MockTransfer transfer;

  setUpAll(() {
    registerFallbackValue(
      const TransferRequest(
        fromAccountNumber: '1',
        toAccountNumber: '2',
        amount: 1,
      ),
    );
  });

  setUp(() => transfer = _MockTransfer());

  Future<void> pumpForm(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          dashboardNotifierProvider.overrideWith((ref) => _LoadedDashboard()),
          transferNotifierProvider.overrideWith(
            (ref) => TransferNotifier(useCase: transfer),
          ),
          favoritesNotifierProvider.overrideWith(
            (ref) => FavoritesNotifier(
              userId: '',
              getFavorites: _MockGetFav(),
              saveFavorite: _MockSaveFav(),
              removeFavorite: _MockRemoveFav(),
            ),
          ),
        ],
        child: AppColorsScope(
          colors: DarkColors(),
          child: const MaterialApp(
            locale: Locale('es'),
            localizationsDelegates: [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: [Locale('en'), Locale('es')],
            home: TransferPage(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('sin cuenta destino muestra el error y no envía', (tester) async {
    await pumpForm(tester);

    await tester.tap(find.text('Enviar transferencia'));
    await tester.pumpAndSettle();

    expect(find.text('Ingresa el número de cuenta de destino'), findsOneWidget);
    verifyNever(() => transfer(any()));
  });

  testWidgets('monto inválido muestra el error y no envía', (tester) async {
    await pumpForm(tester);

    await tester.enterText(find.byType(TextField).at(0), '2000002222');
    await tester.enterText(find.byType(TextField).at(1), '0');
    await tester.tap(find.text('Enviar transferencia'));
    await tester.pumpAndSettle();

    expect(find.text('Ingresa un monto válido'), findsOneWidget);
    verifyNever(() => transfer(any()));
  });

  testWidgets('formulario válido envía la solicitud con operationId', (
    tester,
  ) async {
    // El caso de éxito navega con go_router; aquí se responde con un error
    // de negocio para comprobar la solicitud enviada y el mensaje traducido.
    when(() => transfer(any())).thenThrow(
      const ValidationFailure('Fondos', reason: 'insufficient_funds'),
    );
    await pumpForm(tester);

    await tester.enterText(find.byType(TextField).at(0), '2000002222');
    await tester.enterText(find.byType(TextField).at(1), '150,50');
    await tester.tap(find.text('Enviar transferencia'));
    await tester.pumpAndSettle();

    final request =
        verify(() => transfer(captureAny())).captured.single as TransferRequest;
    expect(request.fromAccountNumber, '1000001111');
    expect(request.toAccountNumber, '2000002222');
    expect(request.amount, 150.5);
    expect(request.operationId, isNotEmpty);
    expect(
      find.text(
        'Saldo insuficiente: el monto más la comisión supera tu saldo.',
      ),
      findsOneWidget,
    );
  });
}
