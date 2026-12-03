class TransferReceipt {
  const TransferReceipt({
    required this.newBalance,
    required this.reference,
    this.fee = 0,
  });

  final double newBalance;
  final String reference;

  final double fee;
}
