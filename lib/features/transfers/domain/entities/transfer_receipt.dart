class TransferReceipt {
  const TransferReceipt({
    required this.newBalance,
    required this.reference,
    this.fee = 0,
  });

  final double newBalance;
  final String reference;

  /// Comisión cobrada por el servidor (0 si no aplica).
  final double fee;
}
