import 'dart:math';

/// Genera un identificador aleatorio de 32 caracteres hexadecimales para
/// identificar una operación (idempotencia en el backend).
String generateOperationId([Random? random]) {
  final rng = random ?? Random.secure();
  final buffer = StringBuffer();
  for (var i = 0; i < 16; i++) {
    buffer.write(rng.nextInt(256).toRadixString(16).padLeft(2, '0'));
  }
  return buffer.toString();
}
