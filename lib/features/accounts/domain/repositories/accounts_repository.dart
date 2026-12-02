import 'package:bank_app/features/accounts/domain/entities/account.dart';

abstract class AccountsRepository {
  Future<List<Account>> getAccountsByUserId(String userId);
}
