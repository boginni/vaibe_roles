import 'dart:math';

import 'radar_state.dart';
import 'run_trigger_enum.dart';

class RunSchedule {
  const RunSchedule({
    this.regularInterval = const Duration(hours: 12),
    this.minimumGap = const Duration(hours: 1),
  });

  final Duration regularInterval;
  final Duration minimumGap;

  DateTime? nextAllowedRunAt(RadarState state) =>
      state.lastRunAt?.add(minimumGap);

  DateTime? nextRegularRunAt(RadarState state) {
    final cycleStart = state.cycleStartAt;

    if (cycleStart == null) {
      return null;
    }

    return _latest(cycleStart.add(regularInterval), nextAllowedRunAt(state));
  }

  DateTime? nextRandomRunAt(RadarState state) {
    final random = state.randomRunAt;
    final nextRegular = nextRegularRunAt(state);

    if (random == null || nextRegular == null) {
      return null;
    }

    final effective = _latest(random, nextAllowedRunAt(state));

    if (effective.isAfter(nextRegular.subtract(minimumGap))) {
      return null;
    }

    return effective;
  }

  bool canRunManually(RadarState state, DateTime now) {
    final allowed = nextAllowedRunAt(state);

    return allowed == null || !now.isBefore(allowed);
  }

  RunTriggerEnum? dueTrigger(RadarState state, DateTime now) {
    if (state.hasPendingRequest && canRunManually(state, now)) {
      return RunTriggerEnum.manual;
    }

    if (state.isPaused) {
      return null;
    }

    if (state.lastRunAt == null || state.cycleStartAt == null) {
      return RunTriggerEnum.startup;
    }

    final regular = nextRegularRunAt(state);

    if (regular != null && !now.isBefore(regular)) {
      return RunTriggerEnum.regular;
    }

    final random = nextRandomRunAt(state);

    if (random != null && !now.isBefore(random)) {
      return RunTriggerEnum.random;
    }

    return null;
  }

  RadarState afterRun(
    RadarState state,
    RunTriggerEnum trigger,
    DateTime startedAt,
    Random random,
  ) {
    final ranAt = state.copyWith(
      lastRunAt: () => startedAt,
      runRequestedAt: () => null,
    );

    return switch (trigger) {
      RunTriggerEnum.startup || RunTriggerEnum.regular => ranAt.copyWith(
        cycleStartAt: () => startedAt,
        randomRunAt: () => pickRandomRunAt(startedAt, random),
      ),
      RunTriggerEnum.random => ranAt.copyWith(randomRunAt: () => null),
      RunTriggerEnum.manual => ranAt,
    };
  }

  DateTime pickRandomRunAt(DateTime cycleStart, Random random) {
    final window = regularInterval - minimumGap * 2;
    final offset = Duration(
      milliseconds: (random.nextDouble() * window.inMilliseconds).round(),
    );

    return cycleStart.add(minimumGap).add(offset);
  }

  DateTime _latest(DateTime a, DateTime? b) {
    if (b == null) {
      return a;
    }

    return a.isAfter(b) ? a : b;
  }
}
