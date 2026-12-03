import 'package:bank_app/features/transfers/domain/entities/transfer_receipt.dart';
import 'package:bank_app/features/transfers/domain/entities/transfer_request.dart';

abstract class TransfersRepository {
  Future<TransferReceipt> transfer(TransferRequest request);
}
