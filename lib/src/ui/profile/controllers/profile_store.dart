import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import 'profile_form_store.dart';

class ProfileStore extends ChangeNotifier
    implements ValueListenable<ProfileStoreState> {
  ProfileStore();

  ProfileStoreState _state = ProfileStoreState.initial();

  ProfileStoreState get state => _state;

  set state(ProfileStoreState value) {
    _state = value;
    notifyListeners();
  }

  @override
  ProfileStoreState get value => _state;

  @override
  void dispose() {
    if (_state case ProfileStoreSuccessState(:final form)) {
      form.dispose();
    }

    super.dispose();
  }
}

sealed class ProfileStoreState {
  const ProfileStoreState();

  factory ProfileStoreState.initial() = ProfileStoreInitialState;

  factory ProfileStoreState.loading() = ProfileStoreLoadingState;

  factory ProfileStoreState.success(ProfileFormStore form) =
      ProfileStoreSuccessState;

  factory ProfileStoreState.failure(Failure failure) = ProfileStoreFailureState;
}

class ProfileStoreInitialState extends ProfileStoreState {
  const ProfileStoreInitialState();
}

class ProfileStoreLoadingState extends ProfileStoreState {
  const ProfileStoreLoadingState();
}

class ProfileStoreSuccessState extends ProfileStoreState {
  const ProfileStoreSuccessState(this.form);

  final ProfileFormStore form;
}

class ProfileStoreFailureState extends ProfileStoreState {
  const ProfileStoreFailureState(this.failure);

  final Failure failure;
}
