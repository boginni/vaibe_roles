import 'dart:math';

import 'package:job_radar_cloud/job_radar_cloud.dart';
import 'package:test/test.dart';

void main() {
  const schedule = RunSchedule();
  final cycleStart = DateTime.utc(2026, 12, 4, 20);
  final nextRegular = DateTime.utc(2026, 12, 5, 8);

  RadarState state({
    DateTime? lastRunAt,
    DateTime? randomRunAt,
    bool isPaused = false,
  }) {
    return RadarState(
      isPaused: isPaused,
      lastRunAt: lastRunAt ?? cycleStart,
      cycleStartAt: cycleStart,
      randomRunAt: randomRunAt,
    );
  }

  test(
    'given it never ran '
    'when checking what is due '
    'then runs at startup',
    () {
      expect(
        schedule.dueTrigger(const RadarState(), cycleStart),
        RunTriggerEnum.startup,
      );
    },
  );

  test(
    'given many cycles '
    'when picking the random run '
    'then it is always at least one hour after the cycle start and one hour '
    'before the next regular run',
    () {
      final random = Random(42);

      for (var i = 0; i < 10000; i++) {
        final pick = schedule.pickRandomRunAt(cycleStart, random);

        expect(
          pick.difference(cycleStart),
          greaterThanOrEqualTo(const Duration(hours: 1)),
        );
        expect(
          nextRegular.difference(pick),
          greaterThanOrEqualTo(const Duration(hours: 1)),
        );
      }
    },
  );

  test(
    'given the random run at 07:40 and the regular one at 08:00 '
    'when computing the next random run '
    'then it is skipped',
    () {
      final s = state(randomRunAt: DateTime.utc(2026, 12, 5, 7, 40));

      expect(schedule.nextRandomRunAt(s), isNull);
      expect(schedule.dueTrigger(s, DateTime.utc(2026, 12, 5, 7, 45)), isNull);
      expect(schedule.dueTrigger(s, nextRegular), RunTriggerEnum.regular);
    },
  );

  test(
    'given a manual run at 06:40 pushes a 06:50 random run to 07:40 '
    'when computing the next random run '
    'then it is skipped because the regular run is at 08:00',
    () {
      final s = state(
        lastRunAt: DateTime.utc(2026, 12, 5, 6, 40),
        randomRunAt: DateTime.utc(2026, 12, 5, 6, 50),
      );

      expect(schedule.nextRandomRunAt(s), isNull);
      expect(schedule.nextRegularRunAt(s), nextRegular);
    },
  );

  test(
    'given a manual run at 01:30 and a random run planned at 02:00 '
    'when computing the next random run '
    'then it waits until 02:30',
    () {
      final s = state(
        lastRunAt: DateTime.utc(2026, 12, 5, 1, 30),
        randomRunAt: DateTime.utc(2026, 12, 5, 2),
      );

      expect(schedule.nextRandomRunAt(s), DateTime.utc(2026, 12, 5, 2, 30));
      expect(schedule.dueTrigger(s, DateTime.utc(2026, 12, 5, 2, 10)), isNull);
      expect(
        schedule.dueTrigger(s, DateTime.utc(2026, 12, 5, 2, 30)),
        RunTriggerEnum.random,
      );
    },
  );

  test(
    'given a manual run at 07:30 '
    'when computing the next regular run '
    'then it moves from 08:00 to 08:30',
    () {
      final s = state(lastRunAt: DateTime.utc(2026, 12, 5, 7, 30));

      expect(schedule.nextRegularRunAt(s), DateTime.utc(2026, 12, 5, 8, 30));
      expect(schedule.dueTrigger(s, DateTime.utc(2026, 12, 5, 8, 10)), isNull);
    },
  );

  test(
    'given the last run 59 minutes ago '
    'when asking for a manual run '
    'then it is refused until the hour has passed',
    () {
      final s = state(lastRunAt: DateTime.utc(2026, 12, 5, 3));

      expect(
        schedule.canRunManually(s, DateTime.utc(2026, 12, 5, 3, 59)),
        isFalse,
      );
      expect(schedule.canRunManually(s, DateTime.utc(2026, 12, 5, 4)), isTrue);
    },
  );

  test(
    'given the radar is paused '
    'when everything is overdue '
    'then nothing runs',
    () {
      final s = state(
        isPaused: true,
        randomRunAt: DateTime.utc(2026, 12, 5, 1),
      );

      expect(schedule.dueTrigger(s, DateTime.utc(2026, 12, 9)), isNull);
    },
  );

  test(
    'given each kind of run '
    'when recording it '
    'then regular runs start a new cycle, random ones are used once '
    'and manual ones only move the last run',
    () {
      final random = Random(1);
      final base = state(randomRunAt: DateTime.utc(2026, 12, 5, 2));
      final at = DateTime.utc(2026, 12, 5, 2);

      final afterRandom = schedule.afterRun(
        base,
        RunTriggerEnum.random,
        at,
        random,
      );
      expect(afterRandom.randomRunAt, isNull);
      expect(afterRandom.cycleStartAt, cycleStart);

      final afterManual = schedule.afterRun(
        base,
        RunTriggerEnum.manual,
        at,
        random,
      );
      expect(afterManual.randomRunAt, base.randomRunAt);
      expect(afterManual.lastRunAt, at);

      final afterRegular = schedule.afterRun(
        base,
        RunTriggerEnum.regular,
        nextRegular,
        random,
      );
      expect(afterRegular.cycleStartAt, nextRegular);
      expect(afterRegular.randomRunAt, isNotNull);
    },
  );

  test(
    'given the owner asked for a check while paused '
    'when it is more than an hour after the last run '
    'then runs it manually and clears the request',
    () {
      final requested = DateTime.utc(2026, 12, 5, 3);
      final s = state(isPaused: true).copyWith(runRequestedAt: () => requested);

      expect(s.hasPendingRequest, isTrue);
      expect(schedule.dueTrigger(s, requested), RunTriggerEnum.manual);

      final after = schedule.afterRun(
        s,
        RunTriggerEnum.manual,
        requested,
        Random(1),
      );
      expect(after.hasPendingRequest, isFalse);
      expect(after.isPaused, isTrue);
    },
  );

  test(
    'given a check requested 20 minutes after the last run '
    'when the hourly tick comes '
    'then waits until the hour has passed',
    () {
      final last = DateTime.utc(2026, 12, 5, 3);
      final s = state(
        lastRunAt: last,
      ).copyWith(runRequestedAt: () => last.add(const Duration(minutes: 20)));

      expect(
        schedule.dueTrigger(s, last.add(const Duration(minutes: 40))),
        isNull,
      );
      expect(
        schedule.dueTrigger(s, last.add(const Duration(minutes: 60))),
        RunTriggerEnum.manual,
      );
    },
  );

  test(
    'given a state '
    'when the app builds the status '
    'then shows next runs, or none while paused',
    () {
      final s = state(randomRunAt: DateTime.utc(2026, 12, 5, 2));

      final running = RadarStatus.fromState(s, isOwner: true);
      expect(running.nextRunAt, DateTime.utc(2026, 12, 5, 2));

      final paused = RadarStatus.fromState(
        s.copyWith(isPaused: true),
        isOwner: false,
      );
      expect(paused.nextRunAt, isNull);
      expect(paused.isOwner, isFalse);
    },
  );
}
