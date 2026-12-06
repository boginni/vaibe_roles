import 'package:job_radar_cloud/job_radar_cloud.dart';

class CloudJobsDatasource {
  const CloudJobsDatasource(this.firestore);

  final FirestoreClient firestore;

  Future<List<RadarJob>> getActiveJobs() async {
    final documents = await firestore.whereEqual(
      CloudPaths.jobs,
      'isActive',
      true,
    );

    return documents.map((e) => RadarJob.fromFields(e.data)).toList();
  }

  Future<RadarState> getRadarState() async {
    final document = await firestore.get(CloudPaths.radarState);

    return document == null
        ? const RadarState()
        : RadarState.fromFields(document.data);
  }

  Future<bool> isOwner(String uid) async {
    return await firestore.get(CloudPaths.owner(uid)) != null;
  }

  Future<void> setPaused({required bool paused}) {
    return firestore.set(
      CloudPaths.radarState,
      {'isPaused': paused},
      mask: RadarState.pauseFields,
    );
  }

  Future<void> requestRun(DateTime at) {
    return firestore.set(
      CloudPaths.radarState,
      {'runRequestedAt': at},
      mask: RadarState.requestFields,
    );
  }
}
