import 'radar_run.dart';
import 'radar_state.dart';
import 'run_schedule.dart';

class RadarStatus {
  const RadarStatus({
    required this.isPaused,
    required this.isOwner,
    required this.hasPendingRequest,
    this.lastRun,
    this.nextRegularRunAt,
    this.nextRandomRunAt,
    this.nextAllowedRunAt,
  });

  factory RadarStatus.fromState(
    RadarState state, {
    required bool isOwner,
    RunSchedule schedule = const RunSchedule(),
  }) {
    return RadarStatus(
      isPaused: state.isPaused,
      isOwner: isOwner,
      hasPendingRequest: state.hasPendingRequest,
      lastRun: state.lastRun,
      nextRegularRunAt: state.isPaused
          ? null
          : schedule.nextRegularRunAt(state),
      nextRandomRunAt: state.isPaused ? null : schedule.nextRandomRunAt(state),
      nextAllowedRunAt: schedule.nextAllowedRunAt(state),
    );
  }

  final bool isPaused;
  final bool isOwner;
  final bool hasPendingRequest;
  final RadarRun? lastRun;
  final DateTime? nextRegularRunAt;
  final DateTime? nextRandomRunAt;
  final DateTime? nextAllowedRunAt;

  DateTime? get nextRunAt {
    final candidates = [
      nextRegularRunAt,
      nextRandomRunAt,
    ].whereType<DateTime>().toList()..sort();

    return candidates.isEmpty ? null : candidates.first;
  }
}
