import 'package:job_radar_cloud/job_radar_cloud.dart';
import 'package:job_radar_core/job_radar_core.dart';

class CloudJobDatasource {
  const CloudJobDatasource(
    this.firestore, {
    this.newestOnlyLifetime = const Duration(days: 30),
  });

  final FirestoreClient firestore;
  final Duration newestOnlyLifetime;

  Future<RadarState> loadState() async {
    final document = await firestore.get(CloudPaths.radarState);

    return document == null
        ? const RadarState()
        : RadarState.fromFields(document.data);
  }

  Future<void> saveSchedule(RadarState state) {
    return firestore.set(
      CloudPaths.radarState,
      state.toFields(),
      mask: RadarState.scheduleFields,
    );
  }

  Future<void> saveLastRun(RadarRun run) {
    return firestore.set(
      CloudPaths.radarState,
      {'lastRun': run.toFields()},
      mask: RadarState.lastRunFields,
    );
  }

  Future<void> requestRun(DateTime requestedAt) {
    return firestore.set(
      CloudPaths.radarState,
      {'runRequestedAt': requestedAt},
      mask: RadarState.requestFields,
    );
  }

  Future<void> setPaused({required bool isPaused}) {
    return firestore.set(
      CloudPaths.radarState,
      {'isPaused': isPaused},
      mask: RadarState.pauseFields,
    );
  }

  Future<int> saveResult(
    List<JobEntity> jobs, {
    required Set<JobSourceEnum> answeredSources,
    required DateTime now,
    Set<JobSourceEnum> newestOnlySources = const {},
  }) async {
    final activeDocuments = await firestore.whereEqual(
      CloudPaths.jobs,
      'isActive',
      true,
    );
    final activeJobs = activeDocuments
        .map((document) => RadarJob.fromFields(document.data))
        .toList();
    final active = {
      for (final radarJob in activeJobs) radarJob.job.id: radarJob,
    };

    final foundIds = jobs.map((job) => job.id).toSet();
    final newJobs = jobs
        .where((job) => active.containsKey(job.id) == false)
        .length;
    final closedJobs = active.values.where((radarJob) {
      final source = radarJob.job.source;
      final wasAnswered = answeredSources.contains(source);
      final isMissing = foundIds.contains(radarJob.job.id) == false;
      final isNewestOnly = newestOnlySources.contains(source);
      final isTooOld =
          now.difference(radarJob.firstSeenAt) > newestOnlyLifetime;
      final canClose = isNewestOnly == false || isTooOld;

      return wasAnswered && isMissing && canClose;
    });

    await firestore.commit([
      for (final job in jobs)
        FirestoreWrite.update(
          CloudPaths.job(job.id),
          RadarJob(
            job: job,
            firstSeenAt: active[job.id]?.firstSeenAt ?? now,
            lastSeenAt: now,
            isActive: true,
          ).toFields(),
        ),

      for (final radarJob in closedJobs)
        FirestoreWrite.update(
          CloudPaths.job(radarJob.job.id),
          {'isActive': false},
          mask: const ['isActive'],
        ),
    ]);

    return newJobs;
  }
}
