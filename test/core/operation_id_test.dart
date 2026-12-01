import 'package:bank_app/core/errors/failure_text.dart';
import 'package:bank_app/core/utils/operation_id.dart';
import 'package:bank_app/l10n/app_localizations_en.dart';
import 'package:bank_app/l10n/app_localizations_es.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('generateOperationId', () {
    test('genera 32 caracteres hexadecimales válidos para el backend', () {
      expect(generateOperationId(), matches(RegExp(r'^[0-9a-f]{32}$')));
    });

    test('dos identificadores seguidos son distintos', () {
      expect(generateOperationId(), isNot(generateOperationId()));
    });
  });

  group('localizedFailureMessage', () {
    final es = AppLocalizationsEs();
    final en = AppLocalizationsEn();

    test('traduce el motivo según el idioma', () {
      expect(
        localizedFailureMessage(
          es,
          reason: 'insufficient_funds',
          fallback: 'x',
        ),
        es.errInsufficientFunds,
      );
      expect(
        localizedFailureMessage(
          en,
          reason: 'insufficient_funds',
          fallback: 'x',
        ),
        en.errInsufficientFunds,
      );
      expect(es.errInsufficientFunds, isNot(en.errInsufficientFunds));
    });

    test('sin motivo o con un motivo desconocido usa el mensaje original', () {
      expect(
        localizedFailureMessage(es, reason: null, fallback: 'Mensaje original'),
        'Mensaje original',
      );
      expect(
        localizedFailureMessage(
          es,
          reason: 'otro',
          fallback: 'Mensaje original',
        ),
        'Mensaje original',
      );
      expect(
        localizedFailureMessage(es, reason: '', fallback: 'Mensaje original'),
        'Mensaje original',
      );
    });
  });
}
