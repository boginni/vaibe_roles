import 'package:job_radar_cloud/job_radar_cloud.dart';
import 'package:job_radar_core/job_radar_core.dart';

class CloudJobStore {
  const CloudJobStore(this.firestore);

  static const newestOnlyLifetime = Duration(days: 30);

  final FirestoreClient firestore;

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

  Future<void> requestRun(DateTime at) {
    return firestore.set(
      CloudPaths.radarState,
      {'runRequestedAt': at},
      mask: RadarState.requestFields,
    );
  }

  Future<void> setPaused({required bool paused}) {
    return firestore.set(
      CloudPaths.radarState,
      {'isPaused': paused},
      mask: RadarState.pauseFields,
    );
  }

  Future<int> saveResult(
    List<JobEntity> jobs, {
    required Set<JobSourceEnum> answeredSources,
    required DateTime now,
    Set<JobSourceEnum> newestOnlySources = const {},
  }) async {
    final active = {
      for (final document in await firestore.whereEqual(
        CloudPaths.jobs,
        'isActive',
        true,
      ))
        RadarJob.fromFields(document.data).job.id: RadarJob.fromFields(
          document.data,
        ),
    };
    final foundIds = jobs.map((e) => e.id).toSet();
    final newJobs = jobs.where((job) => !active.containsKey(job.id)).length;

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
      for (final radarJob in active.values)
        if (answeredSources.contains(radarJob.job.source) &&
            !foundIds.contains(radarJob.job.id) &&
            (!newestOnlySources.contains(radarJob.job.source) ||
                now.difference(radarJob.firstSeenAt) > newestOnlyLifetime))
          FirestoreWrite.update(
            CloudPaths.job(radarJob.job.id),
            {'isActive': false},
            mask: const ['isActive'],
          ),
    ]);

    return newJobs;
  }
}
