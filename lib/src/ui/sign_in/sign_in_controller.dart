import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import 'sign_in_field_error_enum.dart';
import 'sign_in_mode_enum.dart';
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
    store.mode = switch (store.mode) {
      SignInModeEnum.signIn => SignInModeEnum.createAccount,
      SignInModeEnum.createAccount => SignInModeEnum.signIn,
      SignInModeEnum.upgradeGuest => SignInModeEnum.upgradeGuest,
    };
    store.errors = const {};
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
    store.errors = errors;

    return errors.isEmpty;
  }

  Future<Result<UserEntity>> submit() async {
    final mode = store.mode;
    final password = store.passwordController.text;
    store.isSubmitting = true;

    final result = await switch (mode) {
      SignInModeEnum.signIn => authRepository.signIn(email, password),
      SignInModeEnum.createAccount => authRepository.signUp(email, password),
      SignInModeEnum.upgradeGuest => authRepository.upgradeGuest(
        email,
        password,
      ),
    };

    store.isSubmitting = false;

    return result;
  }

  Future<Result<UserEntity>> continueAsGuest() async {
    store.isSubmitting = true;

    final result = await authRepository.continueAsGuest();

    store.isSubmitting = false;

    return result;
  }

  Future<Result<void>> sendPasswordReset() async {
    store.isSubmitting = true;

    final result = await authRepository.sendPasswordReset(email);

    store.isSubmitting = false;

    return result;
  }
}
