enum RunTriggerEnum {
  startup,
  regular,
  random,
  manual,
}

class RadarRun {
  const RadarRun({
    required this.trigger,
    required this.startedAt,
    this.finishedAt,
    this.foundJobs = 0,
    this.newJobs = 0,
    this.failedSources = const {},
    this.error,
  });

  final RunTriggerEnum trigger;
  final DateTime startedAt;
  final DateTime? finishedAt;
  final int foundJobs;
  final int newJobs;
  final Map<String, String> failedSources;
  final String? error;

  factory RadarRun.fromFields(Map<String, Object?> fields) {
    final triggers = RunTriggerEnum.values.where(
      (e) => e.name == fields['trigger'],
    );
    final failed = fields['failedSources'] is Map
        ? fields['failedSources']! as Map
        : const {};

    return RadarRun(
      trigger: triggers.isEmpty ? RunTriggerEnum.manual : triggers.first,
      startedAt: fields['startedAt'] is DateTime
          ? fields['startedAt']! as DateTime
          : DateTime.utc(1970),
      finishedAt: fields['finishedAt'] as DateTime?,
      foundJobs: fields['foundJobs'] as int? ?? 0,
      newJobs: fields['newJobs'] as int? ?? 0,
      failedSources: failed.map((key, value) => MapEntry('$key', '$value')),
      error: fields['error'] as String?,
    );
  }

  Map<String, Object?> toFields() {
    return {
      'trigger': trigger.name,
      'startedAt': startedAt.toUtc(),
      'finishedAt': finishedAt?.toUtc(),
      'foundJobs': foundJobs,
      'newJobs': newJobs,
      'failedSources': failedSources,
      'error': error,
    };
  }
}
