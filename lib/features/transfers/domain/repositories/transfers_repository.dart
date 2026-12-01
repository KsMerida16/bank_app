import 'package:bank_app/features/transfers/domain/entities/transfer_receipt.dart';
import 'package:bank_app/features/transfers/domain/entities/transfer_request.dart';

abstract class TransfersRepository {
  /// Lanza un `Failure` si la transferencia no se puede realizar.
  Future<TransferReceipt> transfer(TransferRequest request);
}
