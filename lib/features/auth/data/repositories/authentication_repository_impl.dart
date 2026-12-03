import 'package:bank_app/core/errors/error_mapper.dart';
import 'package:bank_app/core/errors/failures.dart';
import 'package:bank_app/core/logging/app_logger.dart';
import 'package:bank_app/features/users/data/data_sources/firestore_users_data_source.dart';
import 'package:bank_app/features/users/data/mappers/user_mapper.dart';
import 'package:bank_app/features/users/domain/entities/user.dart';
import 'package:bank_app/features/auth/data/data_sources/firebase_authentication_data_source.dart';
import 'package:bank_app/features/auth/data/models/user_password_model.dart';
import 'package:bank_app/features/auth/domain/repositories/authentication_repository.dart';

class AuthenticationRepositoryImpl implements AuthenticationRepository {
  AuthenticationRepositoryImpl({
    required FirebaseAuthenticationDataSource firebaseAuthenticationDataSource,
    required FirestoreUsersDataSource firestoreUsersDataSource,
  }) : _firebaseAuthenticationDataSource = firebaseAuthenticationDataSource,
       _firestoreUsersDataSource = firestoreUsersDataSource;

  final FirebaseAuthenticationDataSource _firebaseAuthenticationDataSource;
  final FirestoreUsersDataSource _firestoreUsersDataSource;

  @override
  Future<String> getAccessToken() async {
    final token = await _firebaseAuthenticationDataSource.getSessionToken();
    if (token == null) {
      throw const AuthFailure('No hay una sesión activa.');
    }
    return token;
  }

  @override
  Future<bool> isSignedIn() async {
    final sessionToken = await _firebaseAuthenticationDataSource
        .getSessionToken();
    return sessionToken != null;
  }

  @override
  Future<User?> getCurrentUser() async {
    final session = _firebaseAuthenticationDataSource.currentSession();
    if (session == null) {
      return null;
    }
    try {
      final user = await _firestoreUsersDataSource.getUser(session.id);
      return user.toEntity();
    } catch (e) {
      AppLogger.warning(
        'Perfil no disponible al restaurar la sesión '
        '(${mapToFailure(e).runtimeType})',
      );
      return User(email: session.email, name: session.username);
    }
  }

  @override
  Future<User> signInWithEmailAndPassword(String email, String password) async {
    final authModel = await _firebaseAuthenticationDataSource.login(
      UserPasswordModel(email: email, password: password),
    );
    try {
      final user = await _firestoreUsersDataSource.getUser(authModel.id);
      return user.toEntity();
    } catch (e) {
      AppLogger.warning(
        'Perfil no disponible, se usa el de Firebase Auth '
        '(${mapToFailure(e).runtimeType})',
      );
      return User(email: authModel.email, name: authModel.username);
    }
  }

  @override
  Future<void> signOut() async {
    await _firebaseAuthenticationDataSource.logout();
  }
}
