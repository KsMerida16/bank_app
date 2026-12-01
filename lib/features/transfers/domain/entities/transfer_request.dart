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

  /// Identificador de idempotencia: el mismo valor no repite la transferencia.
  final String? operationId;
}
