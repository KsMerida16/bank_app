import 'package:bank_app/features/users/domain/entities/user.dart';

abstract class AuthenticationRepository {
  Future<User> signInWithEmailAndPassword(String email, String password);
  Future<void> signOut();
  Future<bool> isSignedIn();
  Future<User?> getCurrentUser();
  Future<String> getAccessToken();
}
