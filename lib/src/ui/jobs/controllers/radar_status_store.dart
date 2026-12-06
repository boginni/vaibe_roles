import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';
import 'package:job_radar_cloud/job_radar_cloud.dart';

import '../../../domain/dto/entities/user_entity.dart';

class RadarStatusStore extends ChangeNotifier
    implements ValueListenable<RadarStatusStoreState> {
  RadarStatusStoreState _state = RadarStatusStoreState.initial();

  RadarStatusStoreState get state => _state;

  set state(RadarStatusStoreState value) {
    _state = value;
    notifyListeners();
  }

  @override
  RadarStatusStoreState get value => _state;
}

sealed class RadarStatusStoreState {
  const RadarStatusStoreState();

  factory RadarStatusStoreState.initial() = RadarStatusStoreInitialState;

  factory RadarStatusStoreState.hidden() = RadarStatusStoreHiddenState;

  factory RadarStatusStoreState.signedOut() = RadarStatusStoreSignedOutState;

  factory RadarStatusStoreState.failure(Failure failure) =
      RadarStatusStoreFailureState;

  factory RadarStatusStoreState.success(RadarStatus status, UserEntity user) =
      RadarStatusStoreSuccessState;
}

class RadarStatusStoreInitialState extends RadarStatusStoreState {
  const RadarStatusStoreInitialState();
}

class RadarStatusStoreHiddenState extends RadarStatusStoreState {
  const RadarStatusStoreHiddenState();
}

class RadarStatusStoreSignedOutState extends RadarStatusStoreState {
  const RadarStatusStoreSignedOutState();
}

class RadarStatusStoreFailureState extends RadarStatusStoreState {
  const RadarStatusStoreFailureState(this.failure);

  final Failure failure;
}

class RadarStatusStoreSuccessState extends RadarStatusStoreState {
  const RadarStatusStoreSuccessState(this.status, this.user);

  final RadarStatus status;
  final UserEntity user;
}
