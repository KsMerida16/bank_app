String toPlainText(String value) {
  return value
      .replaceAll(RegExp(r'\*\*|__|`'), '')
      .replaceAllMapped(RegExp(r'^\s*[*-]\s+', multiLine: true), (_) => '• ')
      .replaceAll(RegExp(r'\n{3,}'), '\n\n')
      .trim();
}
