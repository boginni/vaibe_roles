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

    return documents
        .map((document) => RadarJob.fromFields(document.data))
        .toList();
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

  Future<void> setPaused({required bool isPaused}) {
    return firestore.set(
      CloudPaths.radarState,
      {'isPaused': isPaused},
      mask: RadarState.pauseFields,
    );
  }

  Future<void> requestRun(DateTime requestedAt) {
    return firestore.set(
      CloudPaths.radarState,
      {'runRequestedAt': requestedAt},
      mask: RadarState.requestFields,
    );
  }
}
