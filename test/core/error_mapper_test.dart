import 'package:bank_app/core/errors/error_mapper.dart';
import 'package:bank_app/core/errors/failures.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('error de negocio del backend conserva el motivo estable', () {
    final failure = mapToFailure(
      FirebaseFunctionsException(
        message: 'Saldo insuficiente',
        code: 'failed-precondition',
        details: {'reason': 'insufficient_funds'},
      ),
    );

    expect(failure, isA<ValidationFailure>());
    expect(failure.reason, 'insufficient_funds');
    expect(failure.message, 'Saldo insuficiente');
  });

  test('operación repetida con otros datos -> ValidationFailure', () {
    final failure = mapToFailure(
      FirebaseFunctionsException(
        message: 'Esta operación ya se usó con otros datos.',
        code: 'already-exists',
        details: {'reason': 'operation_conflict'},
      ),
    );

    expect(failure, isA<ValidationFailure>());
    expect(failure.reason, 'operation_conflict');
  });

  test('sin detalles el motivo es nulo y se usa el mensaje', () {
    final failure = mapToFailure(
      FirebaseFunctionsException(message: 'No existe', code: 'not-found'),
    );

    expect(failure, isA<NotFoundFailure>());
    expect(failure.reason, isNull);
  });

  test('un Failure ya tipado se devuelve igual', () {
    const original = ValidationFailure('x', reason: 'amount_invalid');

    expect(mapToFailure(original), same(original));
  });
}
