import 'package:bank_app/core/di/core_providers.dart';
import 'package:bank_app/features/transfers/data/data_sources/transfers_functions_data_source.dart';
import 'package:bank_app/features/transfers/data/repositories/transfers_repository_impl.dart';
import 'package:bank_app/features/transfers/domain/repositories/transfers_repository.dart';
import 'package:bank_app/features/transfers/domain/use_cases/transfer_funds_use_case.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final transfersRepositoryProvider = Provider<TransfersRepository>(
  (ref) => TransfersRepositoryImpl(
    dataSource: TransfersFunctionsDataSource(
      functions: ref.watch(firebaseFunctionsProvider),
    ),
  ),
);

final transferFundsUseCaseProvider = Provider<TransferFundsUseCase>(
  (ref) => TransferFundsUseCase(
    repository: ref.watch(transfersRepositoryProvider),
  ),
);