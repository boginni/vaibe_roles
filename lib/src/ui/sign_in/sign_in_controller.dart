import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import 'sign_in_store.dart';

class SignInController {
  final AuthRepository authRepository;
  final SignInStore store;

  const SignInController(
    this.authRepository, {
    required this.store,
  });

  void toggleMode() {
    store.state = SignInStoreState.editing(switch (store.state.mode) {
      SignInModeEnum.signIn => SignInModeEnum.createAccount,
      SignInModeEnum.createAccount => SignInModeEnum.signIn,
      SignInModeEnum.upgradeGuest => SignInModeEnum.upgradeGuest,
    });
  }

  Future<Result<UserEntity>> submit(String email, String password) async {
    final mode = store.state.mode;
    store.state = SignInStoreState.submitting(mode);

    final result = await switch (mode) {
      SignInModeEnum.signIn => authRepository.signIn(email, password),
      SignInModeEnum.createAccount => authRepository.signUp(email, password),
      SignInModeEnum.upgradeGuest => authRepository.upgradeGuest(
        email,
        password,
      ),
    };

    store.state = SignInStoreState.editing(mode);

    return result;
  }

  Future<Result<UserEntity>> continueAsGuest() async {
    final mode = store.state.mode;
    store.state = SignInStoreState.submitting(mode);

    final result = await authRepository.continueAsGuest();

    store.state = SignInStoreState.editing(mode);

    return result;
  }

  Future<Result<void>> sendPasswordReset(String email) async {
    final mode = store.state.mode;
    store.state = SignInStoreState.submitting(mode);

    final result = await authRepository.sendPasswordReset(email);

    store.state = SignInStoreState.editing(mode);

    return result;
  }
}
