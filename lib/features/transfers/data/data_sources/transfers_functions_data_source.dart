import 'package:cloud_functions/cloud_functions.dart';

/// Llama a la Cloud Function `transfer_funds` (backend en Python).
class TransfersFunctionsDataSource {
  const TransfersFunctionsDataSource({required this.functions});

  final FirebaseFunctions functions;

  Future<Map<String, dynamic>> transferFunds({
    required String fromAccountNumber,
    required String toAccountNumber,
    required double amount,
    required String note,
    String? operationId,
  }) async {
    final result = await functions.httpsCallable('transfer_funds').call({
      'fromAccountNumber': fromAccountNumber,
      'toAccountNumber': toAccountNumber,
      'amount': amount.toStringAsFixed(2),
      'note': note,
      'operationId': ?operationId,
    });
    return Map<String, dynamic>.from(result.data as Map);
  }
}
