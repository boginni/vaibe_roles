import 'dart:math';

import 'package:job_radar_cloud/job_radar_cloud.dart';
import 'package:job_radar_core/job_radar_core.dart';

import 'cloud_job_store.dart';

class Collector {
  Collector({
    required this.store,
    required this.service,
    this.params = const SearchJobsParamsEntity(),
    this.schedule = const RunSchedule(),
    Random? random,
    DateTime Function()? clock,
    void Function(String message)? log,
  }) : _random = random ?? Random(),
       _clock = clock ?? (() => DateTime.now().toUtc()),
       _log = log ?? ((_) {});

  final CloudJobStore store;
  final JobSearchService service;
  final SearchJobsParamsEntity params;
  final RunSchedule schedule;
  final Random _random;
  final DateTime Function() _clock;
  final void Function(String message) _log;

  Future<void> requestRun() async {
    await store.requestRun(_clock());
    _log('check requested');
  }

  Future<void> setPaused({required bool paused}) async {
    await store.setPaused(paused: paused);
    _log(paused ? 'paused' : 'resumed');
  }

  Future<RadarState> loadState() => store.loadState();

  DateTime? nextCheckAt(RadarState state) {
    if (state.hasPendingRequest) {
      return schedule.nextAllowedRunAt(state) ?? state.runRequestedAt;
    }

    if (state.isPaused) {
      return null;
    }

    final next = [
      schedule.nextRegularRunAt(state),
      schedule.nextRandomRunAt(state),
    ].whereType<DateTime>().toList()..sort();

    return next.isEmpty ? null : next.first;
  }

  Future<RadarRun?> collectIfDue() async {
    final state = await store.loadState();
    final startedAt = _clock();
    final trigger = schedule.dueTrigger(state, startedAt);

    if (trigger == null) {
      _log(_nothingDue(state));
      return null;
    }

    await store.saveSchedule(
      schedule.afterRun(state, trigger, startedAt, _random),
    );
    _log('run started (${trigger.name})');

    final run = await _search(trigger, startedAt);
    await store.saveLastRun(run);

    _log(
      'run finished (${trigger.name}): ${run.foundJobs} found, '
      '${run.newJobs} new'
      '${run.failedSources.isEmpty ? '' : ', failed: ${run.failedSources.keys.join(', ')}'}'
      '${run.error == null ? '' : ', error: ${run.error}'}',
    );

    return run;
  }

  Future<RadarRun> _search(RunTriggerEnum trigger, DateTime startedAt) async {
    try {
      final result = await service.search(params);
      final answered = service.datasources
          .map((e) => e.source)
          .toSet()
          .difference(result.failedSources.keys.toSet());
      final newJobs = await store.saveResult(
        result.jobs,
        answeredSources: answered,
        newestOnlySources: {
          for (final datasource in service.datasources)
            if (datasource.listsOnlyNewest) datasource.source,
        },
        now: _clock(),
      );

      return RadarRun(
        trigger: trigger,
        startedAt: startedAt,
        finishedAt: _clock(),
        foundJobs: result.jobs.length,
        newJobs: newJobs,
        failedSources: {
          for (final entry in result.failedSources.entries)
            entry.key.name: _short(entry.value.toString()),
        },
      );
    } catch (e) {
      return RadarRun(
        trigger: trigger,
        startedAt: startedAt,
        finishedAt: _clock(),
        error: _short(e.toString()),
      );
    }
  }

  String _nothingDue(RadarState state) {
    if (state.hasPendingRequest) {
      return 'check requested: runs on the first tick after '
          '${schedule.nextAllowedRunAt(state)?.toIso8601String()}';
    }

    if (state.isPaused) {
      return 'paused: nothing to do';
    }

    final next = nextCheckAt(state);

    return next == null
        ? 'nothing due'
        : 'nothing due: next check at ${next.toIso8601String()}';
  }

  String _short(String text) =>
      text.length > 300 ? '${text.substring(0, 300)}…' : text;
}
