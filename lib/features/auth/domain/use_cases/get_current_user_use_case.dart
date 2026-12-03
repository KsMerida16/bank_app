import 'package:bank_app/features/auth/domain/repositories/authentication_repository.dart';
import 'package:bank_app/features/users/domain/entities/user.dart';

class GetCurrentUserUseCase {
  GetCurrentUserUseCase({
    required AuthenticationRepository authenticationRepository,
  }) : _authenticationRepository = authenticationRepository;

  final AuthenticationRepository _authenticationRepository;

  Future<User?> call() => _authenticationRepository.getCurrentUser();
}
