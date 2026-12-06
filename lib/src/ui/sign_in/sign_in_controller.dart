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

  String get email => store.emailController.text.trim();

  void toggleMode() {
    store.state = SignInStoreState.editing(switch (store.state.mode) {
      SignInModeEnum.signIn => SignInModeEnum.createAccount,
      SignInModeEnum.createAccount => SignInModeEnum.signIn,
      SignInModeEnum.upgradeGuest => SignInModeEnum.upgradeGuest,
    });
  }

  bool validate() {
    return _setErrors({
      if (!_isValidEmail(email)) SignInFieldErrorEnum.invalidEmail,
      if (store.passwordController.text.length < 6)
        SignInFieldErrorEnum.passwordTooShort,
    });
  }

  bool validateEmail() {
    return _setErrors({
      if (!_isValidEmail(email)) SignInFieldErrorEnum.invalidEmail,
    });
  }

  bool _isValidEmail(String email) =>
      email.contains('@') && email.contains('.');

  bool _setErrors(Set<SignInFieldErrorEnum> errors) {
    store.state = SignInStoreState.editing(store.state.mode, errors: errors);

    return errors.isEmpty;
  }

  Future<Result<UserEntity>> submit() async {
    final mode = store.state.mode;
    final password = store.passwordController.text;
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

  Future<Result<void>> sendPasswordReset() async {
    final mode = store.state.mode;
    store.state = SignInStoreState.submitting(mode);

    final result = await authRepository.sendPasswordReset(email);

    store.state = SignInStoreState.editing(mode);

    return result;
  }
}
