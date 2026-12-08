import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'sign_in_field_error_enum.dart';
import 'sign_in_mode_enum.dart';

class SignInStore extends ChangeNotifier
    implements ValueListenable<SignInStore> {
  SignInStore({SignInModeEnum mode = SignInModeEnum.signIn}) : _mode = mode;

  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  SignInModeEnum _mode;
  Set<SignInFieldErrorEnum> _errors = const {};
  bool _isSubmitting = false;

  SignInModeEnum get mode => _mode;

  Set<SignInFieldErrorEnum> get errors => _errors;

  bool get isSubmitting => _isSubmitting;

  set mode(SignInModeEnum value) {
    _mode = value;
    notifyListeners();
  }

  set errors(Set<SignInFieldErrorEnum> value) {
    _errors = value;
    notifyListeners();
  }

  set isSubmitting(bool value) {
    _isSubmitting = value;
    notifyListeners();
  }

  @override
  SignInStore get value => this;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}
