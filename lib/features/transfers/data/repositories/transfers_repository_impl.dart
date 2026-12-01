import 'package:bank_app/core/errors/error_mapper.dart';
import 'package:bank_app/features/transfers/data/data_sources/transfers_functions_data_source.dart';
import 'package:bank_app/features/transfers/domain/entities/transfer_receipt.dart';
import 'package:bank_app/features/transfers/domain/entities/transfer_request.dart';
import 'package:bank_app/features/transfers/domain/repositories/transfers_repository.dart';

class TransfersRepositoryImpl implements TransfersRepository {
  const TransfersRepositoryImpl({required this.dataSource});

  final TransfersFunctionsDataSource dataSource;

  @override
  Future<TransferReceipt> transfer(TransferRequest request) async {
    try {
      final data = await dataSource.transferFunds(
        fromAccountNumber: request.fromAccountNumber,
        toAccountNumber: request.toAccountNumber,
        amount: request.amount,
        note: request.note,
        operationId: request.operationId,
      );
      return TransferReceipt(
        newBalance: (data['newBalance'] as num).toDouble(),
        reference: data['reference'] as String,
        fee: (data['fee'] as num?)?.toDouble() ?? 0,
      );
    } catch (e) {
      throw mapToFailure(e, context: 'realizar la transferencia');
    }
  }
}
