import 'package:bank_app/core/utils/plain_text.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('quita negritas y comillas de codigo', () {
    expect(
      toPlainText('Tu cuenta **A2** tiene `Q 6.00` de comision'),
      'Tu cuenta A2 tiene Q 6.00 de comision',
    );
  });

  test('convierte viñetas con asterisco o guion', () {
    expect(toPlainText('* uno\n- dos'), '• uno\n• dos');
  });

  test('deja intactos los numeros y los textos normales', () {
    expect(toPlainText('1. Desde que cuenta?'), '1. Desde que cuenta?');
    expect(toPlainText('Q 10.00 - total Q 610.00'), 'Q 10.00 - total Q 610.00');
  });

  test('colapsa saltos de linea de mas', () {
    expect(toPlainText('a\n\n\n\nb'), 'a\n\nb');
  });
}
