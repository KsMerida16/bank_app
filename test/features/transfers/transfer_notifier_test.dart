import 'package:bank_app/core/errors/failures.dart';
import 'package:bank_app/features/transfers/domain/entities/transfer_receipt.dart';
import 'package:bank_app/features/transfers/domain/entities/transfer_request.dart';
import 'package:bank_app/features/transfers/domain/use_cases/transfer_funds_use_case.dart';
import 'package:bank_app/features/transfers/presentation/state/transfer_notifier.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockUseCase extends Mock implements TransferFundsUseCase {}

void main() {
  const request = TransferRequest(
    fromAccountNumber: '1000001111',
    toAccountNumber: '2000002222',
    amount: 10,
  );
  late _MockUseCase useCase;
  late TransferNotifier notifier;

  setUp(() {
    useCase = _MockUseCase();
    notifier = TransferNotifier(useCase: useCase);
    registerFallbackValue(request);
  });

  test('éxito -> TransferSuccess con el comprobante', () async {
    when(() => useCase(any())).thenAnswer(
      (_) async => const TransferReceipt(newBalance: 90, reference: 'r1'),
    );

    await notifier.submit(request);

    final state = notifier.state;
    expect(state, isA<TransferSuccess>());
    expect((state as TransferSuccess).receipt.newBalance, 90);
  });

  test('éxito con comisión -> el comprobante conserva la comisión', () async {
    when(() => useCase(any())).thenAnswer(
      (_) async =>
          const TransferReceipt(newBalance: 85, reference: 'r2', fee: 5),
    );

    await notifier.submit(request);

    final state = notifier.state as TransferSuccess;
    expect(state.receipt.fee, 5);
    expect(state.receipt.newBalance, 85);
  });

  test('falla de regla de negocio -> TransferError con el mensaje', () async {
    when(
      () => useCase(any()),
    ).thenThrow(const ValidationFailure('Saldo insuficiente.'));

    await notifier.submit(request);

    final state = notifier.state;
    expect(state, isA<TransferError>());
    expect((state as TransferError).message, 'Saldo insuficiente.');
  });
}
