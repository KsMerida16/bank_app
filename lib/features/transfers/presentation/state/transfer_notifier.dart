import 'package:bank_app/core/errors/error_mapper.dart';
import 'package:bank_app/features/transfers/di/transfers_providers.dart';
import 'package:bank_app/features/transfers/domain/entities/transfer_receipt.dart';
import 'package:bank_app/features/transfers/domain/entities/transfer_request.dart';
import 'package:bank_app/features/transfers/domain/use_cases/transfer_funds_use_case.dart';
import 'package:flutter_riverpod/legacy.dart';

sealed class TransferState {
  const TransferState();
}

class TransferIdle extends TransferState {
  const TransferIdle();
}

class TransferLoading extends TransferState {
  const TransferLoading();
}

class TransferSuccess extends TransferState {
  const TransferSuccess(this.receipt);
  final TransferReceipt receipt;
}

class TransferError extends TransferState {
  const TransferError(this.message, {this.reason});
  final String message;

  /// Motivo estable del backend para mostrar el mensaje traducido.
  final String? reason;
}

final transferNotifierProvider =
    StateNotifierProvider.autoDispose<TransferNotifier, TransferState>(
      (ref) =>
          TransferNotifier(useCase: ref.watch(transferFundsUseCaseProvider)),
    );

class TransferNotifier extends StateNotifier<TransferState> {
  TransferNotifier({required TransferFundsUseCase useCase})
    : _useCase = useCase,
      super(const TransferIdle());

  final TransferFundsUseCase _useCase;

  Future<void> submit(TransferRequest request) async {
    if (state is TransferLoading) return;
    state = const TransferLoading();
    try {
      state = TransferSuccess(await _useCase(request));
    } catch (e) {
      final failure = mapToFailure(e);
      state = TransferError(failure.message, reason: failure.reason);
    }
  }
}
