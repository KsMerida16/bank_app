String maskAccount(String number) {
  final n = number.trim();
  if (n.length <= 4) return n;
  return '***${n.substring(n.length - 4)}';
}
