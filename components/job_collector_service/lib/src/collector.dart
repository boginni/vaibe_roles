import 'dart:math';

import 'package:job_radar_cloud/job_radar_cloud.dart';
import 'package:job_radar_core/job_radar_core.dart';

import 'cloud_job_datasource.dart';

class Collector {
  Collector({
    required this.datasource,
    required this.service,
    this.params = const SearchJobsParamsEntity(),
    this.schedule = const RunSchedule(),
    Random? random,
    DateTime Function()? clock,
    void Function(String message)? log,
  }) : _random = random ?? Random(),
       _clock = clock ?? (() => DateTime.now().toUtc()),
       _log = log ?? ((_) {});

  final CloudJobDatasource datasource;
  final JobSearchService service;
  final SearchJobsParamsEntity params;
  final RunSchedule schedule;
  final Random _random;
  final DateTime Function() _clock;
  final void Function(String message) _log;

  Future<void> requestRun() async {
    await datasource.requestRun(_clock());
    _log('check requested');
  }

  Future<void> setPaused({required bool isPaused}) async {
    await datasource.setPaused(isPaused: isPaused);
    _log(isPaused ? 'paused' : 'resumed');
  }

  Future<RadarState> loadState() => datasource.loadState();

  DateTime? nextCheckAt(RadarState state) {
    if (state.hasPendingRequest) {
      return schedule.nextAllowedRunAt(state) ?? state.runRequestedAt;
    }

    if (state.isPaused) {
      return null;
    }

    final nextChecks = [
      schedule.nextRegularRunAt(state),
      schedule.nextRandomRunAt(state),
    ].whereType<DateTime>().toList()..sort();

    return nextChecks.isEmpty ? null : nextChecks.first;
  }

  Future<RadarRun?> collectIfDue() async {
    final state = await datasource.loadState();
    final startedAt = _clock();
    final trigger = schedule.dueTrigger(state, startedAt);

    if (trigger == null) {
      _log(_describeNothingDue(state));

      return null;
    }

    await datasource.saveSchedule(
      schedule.afterRun(state, trigger, startedAt, _random),
    );
    _log('run started (${trigger.name})');

    final run = await _searchJobs(trigger, startedAt);

    await datasource.saveLastRun(run);

    _log(
      'run finished (${trigger.name}): ${run.foundJobs} found, '
      '${run.newJobs} new'
      '${run.failedSources.isEmpty ? '' : ', failed: ${run.failedSources.keys.join(', ')}'}'
      '${run.error == null ? '' : ', error: ${run.error}'}',
    );

    return run;
  }

  Future<RadarRun> _searchJobs(
    RunTriggerEnum trigger,
    DateTime startedAt,
  ) async {
    try {
      final result = await service.search(params);
      final answered = service.datasources
          .map((sourceDatasource) => sourceDatasource.source)
          .toSet()
          .difference(result.failedSources.keys.toSet());
      final newJobs = await datasource.saveResult(
        result.jobs,
        answeredSources: answered,
        newestOnlySources: service.datasources
            .where((sourceDatasource) => sourceDatasource.listsOnlyNewest)
            .map((sourceDatasource) => sourceDatasource.source)
            .toSet(),
        now: _clock(),
      );

      return RadarRun(
        trigger: trigger,
        startedAt: startedAt,
        finishedAt: _clock(),
        foundJobs: result.jobs.length,
        newJobs: newJobs,
        failedSources: {
          for (final sourceFailure in result.failedSources.entries)
            sourceFailure.key.name: _shortenText(
              sourceFailure.value.toString(),
            ),
        },
      );
    } catch (e) {
      return RadarRun(
        trigger: trigger,
        startedAt: startedAt,
        finishedAt: _clock(),
        error: _shortenText(e.toString()),
      );
    }
  }

  String _describeNothingDue(RadarState state) {
    if (state.hasPendingRequest) {
      return 'check requested: runs on the first tick after '
          '${schedule.nextAllowedRunAt(state)?.toIso8601String()}';
    }

    if (state.isPaused) {
      return 'paused: nothing to do';
    }

    final nextCheck = nextCheckAt(state);

    return nextCheck == null
        ? 'nothing due'
        : 'nothing due: next check at ${nextCheck.toIso8601String()}';
  }

  String _shortenText(String text) =>
      text.length > 300 ? '${text.substring(0, 300)}…' : text;
}
