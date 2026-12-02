import 'package:bank_app/features/users/domain/entities/user.dart';

abstract class UsersRepository {
  Future<User> getUser(String userId);
}
