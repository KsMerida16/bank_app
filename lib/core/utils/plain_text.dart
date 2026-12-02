/// Quita el formato Markdown que a veces añaden los modelos de lenguaje, ya
/// que la app muestra texto plano (si no, se ven asteriscos sueltos).
String toPlainText(String value) {
  return value
      .replaceAll(RegExp(r'\*\*|__|`'), '')
      .replaceAllMapped(RegExp(r'^\s*[*-]\s+', multiLine: true), (_) => '• ')
      .replaceAll(RegExp(r'\n{3,}'), '\n\n')
      .trim();
}
