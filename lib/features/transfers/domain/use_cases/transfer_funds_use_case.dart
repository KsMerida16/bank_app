import 'package:bank_app/features/transfers/domain/entities/transfer_receipt.dart';
import 'package:bank_app/features/transfers/domain/entities/transfer_request.dart';
import 'package:bank_app/features/transfers/domain/repositories/transfers_repository.dart';

class TransferFundsUseCase {
  const TransferFundsUseCase({required this.repository});

  final TransfersRepository repository;

  Future<TransferReceipt> call(TransferRequest request) =>
      repository.transfer(request);
}
