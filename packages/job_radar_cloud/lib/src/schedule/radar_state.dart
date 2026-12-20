import 'radar_run.dart';

class RadarState {
  const RadarState({
    this.isPaused = false,
    this.lastRunAt,
    this.cycleStartAt,
    this.randomRunAt,
    this.runRequestedAt,
    this.lastRun,
  });

  static const pauseFields = ['isPaused'];
  static const requestFields = ['runRequestedAt'];
  static const scheduleFields = [
    'lastRunAt',
    'cycleStartAt',
    'randomRunAt',
    'runRequestedAt',
  ];
  static const lastRunFields = ['lastRun'];

  final bool isPaused;
  final DateTime? lastRunAt;
  final DateTime? cycleStartAt;
  final DateTime? randomRunAt;
  final DateTime? runRequestedAt;
  final RadarRun? lastRun;

  bool get hasPendingRequest {
    final requestedAt = runRequestedAt;
    final ranAt = lastRunAt;

    return requestedAt != null && (ranAt == null || requestedAt.isAfter(ranAt));
  }

  RadarState copyWith({
    bool? isPaused,
    DateTime? Function()? lastRunAt,
    DateTime? Function()? cycleStartAt,
    DateTime? Function()? randomRunAt,
    DateTime? Function()? runRequestedAt,
    RadarRun? Function()? lastRun,
  }) {
    return RadarState(
      isPaused: isPaused ?? this.isPaused,
      lastRunAt: lastRunAt == null ? this.lastRunAt : lastRunAt(),
      cycleStartAt: cycleStartAt == null ? this.cycleStartAt : cycleStartAt(),
      randomRunAt: randomRunAt == null ? this.randomRunAt : randomRunAt(),
      runRequestedAt: runRequestedAt == null
          ? this.runRequestedAt
          : runRequestedAt(),
      lastRun: lastRun == null ? this.lastRun : lastRun(),
    );
  }

  factory RadarState.fromFields(Map<String, Object?> fields) {
    DateTime? date(String fieldName) => fields[fieldName] as DateTime?;

    final lastRun = fields['lastRun'];

    return RadarState(
      isPaused: fields['isPaused'] == true,
      lastRunAt: date('lastRunAt'),
      cycleStartAt: date('cycleStartAt'),
      randomRunAt: date('randomRunAt'),
      runRequestedAt: date('runRequestedAt'),
      lastRun: lastRun is Map<String, Object?>
          ? RadarRun.fromFields(lastRun)
          : null,
    );
  }

  Map<String, Object?> toFields() {
    return {
      'isPaused': isPaused,
      'lastRunAt': lastRunAt?.toUtc(),
      'cycleStartAt': cycleStartAt?.toUtc(),
      'randomRunAt': randomRunAt?.toUtc(),
      'runRequestedAt': runRequestedAt?.toUtc(),
      'lastRun': lastRun?.toFields(),
    };
  }
}
