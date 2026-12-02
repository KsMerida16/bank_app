import 'package:bank_app/features/accounts/domain/entities/account.dart';
import 'package:bank_app/features/accounts/domain/repositories/accounts_repository.dart';

class GetAccountsUseCase {
  GetAccountsUseCase({required AccountsRepository accountsRepository})
    : _accountsRepository = accountsRepository;

  final AccountsRepository _accountsRepository;

  Future<List<Account>> execute(String userId) {
    return _accountsRepository.getAccountsByUserId(userId);
  }
}
