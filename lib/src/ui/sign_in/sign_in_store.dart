import 'package:flutter/foundation.dart';

enum SignInModeEnum {
  signIn,
  createAccount,
  upgradeGuest,
}

class SignInStore extends ChangeNotifier
    implements ValueListenable<SignInStoreState> {
  SignInStore({SignInModeEnum mode = SignInModeEnum.signIn})
    : _state = SignInStoreState.editing(mode);

  SignInStoreState _state;

  SignInStoreState get state => _state;

  set state(SignInStoreState value) {
    _state = value;
    notifyListeners();
  }

  @override
  SignInStoreState get value => _state;
}

sealed class SignInStoreState {
  const SignInStoreState(this.mode);

  final SignInModeEnum mode;

  factory SignInStoreState.editing(SignInModeEnum mode) =
      SignInStoreEditingState;

  factory SignInStoreState.submitting(SignInModeEnum mode) =
      SignInStoreSubmittingState;
}

class SignInStoreEditingState extends SignInStoreState {
  const SignInStoreEditingState(super.mode);
}

class SignInStoreSubmittingState extends SignInStoreState {
  const SignInStoreSubmittingState(super.mode);
}
