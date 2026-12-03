import 'package:bank_app/core/logging/app_logger.dart';
import 'package:bank_app/features/auth/di/auth_providers.dart';
import 'package:bank_app/features/auth/domain/use_cases/get_current_user_use_case.dart';
import 'package:bank_app/features/auth/domain/use_cases/signed_in_use_case.dart';
import 'package:bank_app/features/auth/domain/use_cases/sing_in_use_case.dart';
import 'package:bank_app/features/auth/presentation/state/sign_in_state.dart';
import 'package:riverpod/legacy.dart';

final signInRiverpodProvider =
    StateNotifierProvider<SignInNotifier, SignInState>(
      (ref) => SignInNotifier(
        signInUseCase: ref.watch(signInUseCaseProvider),
        signedInUseCase: ref.watch(signedInUseCaseProvider),
        getCurrentUserUseCase: ref.watch(getCurrentUserUseCaseProvider),
      ),
    );

class SignInNotifier extends StateNotifier<SignInState> {
  SignInNotifier({
    required SignInUseCase signInUseCase,
    required SignedInUseCase signedInUseCase,
    required GetCurrentUserUseCase getCurrentUserUseCase,
  }) : _signInUseCase = signInUseCase,
       _isSignedInUseCase = signedInUseCase,
       _getCurrentUserUseCase = getCurrentUserUseCase,
       super(SignInInitialState());

  final SignInUseCase _signInUseCase;
  final SignedInUseCase _isSignedInUseCase;
  final GetCurrentUserUseCase _getCurrentUserUseCase;

  Future<void> checkIfLogged() async {
    state = SignInCheckingCacheState();

    try {
      final isLogged = await _isSignedInUseCase.call();

      if (isLogged) {
        final user = await _getCurrentUserUseCase.call();
        final name = user?.fullName ?? '';
        state = SignInSuccessState(
          name.isEmpty ? 'Usuario' : name,
          user?.gender ?? '',
          user?.image ?? '',
        );
      } else {
        state = SignInInitialState();
      }
    } catch (e) {
      AppLogger.warning('No se pudo verificar la sesión: $e');
      state = SignInInitialState();
    }
  }

  Future<bool> login(String email, String password) async {
    state = SignInLoadingState();

    try {
      final user = await _signInUseCase.call(email, password);
      state = SignInSuccessState(
        user.fullName,
        user.gender ?? '',
        user.image ?? '',
      );

      return true;
    } catch (e, st) {
      AppLogger.error('Fallo el inicio de sesión', e, st);

      state = SignInErrorState('Error al iniciar sesión: $e');
      return false;
    }
  }

  void signOut() {
    state = SignInInitialState();
  }

  void loginWithFacebook() {}
}
