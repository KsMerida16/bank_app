class TransferRequest {
  const TransferRequest({
    required this.fromAccountNumber,
    required this.toAccountNumber,
    required this.amount,
    this.note = '',
    this.operationId,
  });

  final String fromAccountNumber;
  final String toAccountNumber;
  final double amount;
  final String note;

  final String? operationId;
}
