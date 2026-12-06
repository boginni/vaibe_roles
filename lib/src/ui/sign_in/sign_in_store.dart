import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

enum SignInModeEnum {
  signIn,
  createAccount,
  upgradeGuest,
}

enum SignInFieldErrorEnum {
  invalidEmail,
  passwordTooShort,
}

class SignInStore extends ChangeNotifier
    implements ValueListenable<SignInStoreState> {
  SignInStore({SignInModeEnum mode = SignInModeEnum.signIn})
    : _state = SignInStoreState.editing(mode);

  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  SignInStoreState _state;

  SignInStoreState get state => _state;

  set state(SignInStoreState value) {
    _state = value;
    notifyListeners();
  }

  @override
  SignInStoreState get value => _state;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}

sealed class SignInStoreState {
  const SignInStoreState(this.mode, {this.errors = const {}});

  final SignInModeEnum mode;
  final Set<SignInFieldErrorEnum> errors;

  factory SignInStoreState.editing(
    SignInModeEnum mode, {
    Set<SignInFieldErrorEnum> errors,
  }) = SignInStoreEditingState;

  factory SignInStoreState.submitting(
    SignInModeEnum mode, {
    Set<SignInFieldErrorEnum> errors,
  }) = SignInStoreSubmittingState;
}

class SignInStoreEditingState extends SignInStoreState {
  const SignInStoreEditingState(super.mode, {super.errors});
}

class SignInStoreSubmittingState extends SignInStoreState {
  const SignInStoreSubmittingState(super.mode, {super.errors});
}
