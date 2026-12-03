abstract interface class TransfersDataSource {
  Future<Map<String, dynamic>> transferFunds({
    required String fromAccountNumber,
    required String toAccountNumber,
    required double amount,
    required String note,
    String? operationId,
  });
}
