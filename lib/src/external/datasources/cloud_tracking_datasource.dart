import 'package:job_radar_cloud/job_radar_cloud.dart';

class CloudTrackingDatasource {
  const CloudTrackingDatasource(this.firestore);

  final FirestoreClient firestore;

  Future<List<TrackedJobRecord>> getAll(String uid) async {
    final documents = await firestore.list(CloudPaths.tracked(uid));

    return documents
        .map((document) => TrackedJobRecord.fromFields(document.data))
        .toList();
  }

  Future<TrackedJobRecord?> get(String uid, String jobId) async {
    final document = await firestore.get(CloudPaths.trackedJob(uid, jobId));

    return document == null ? null : TrackedJobRecord.fromFields(document.data);
  }

  Future<void> put(String uid, TrackedJobRecord record) {
    return firestore.set(
      CloudPaths.trackedJob(uid, record.job.id),
      record.toFields(),
    );
  }

  Future<void> save(String uid, TrackedJobRecord record) {
    if (record.isEmpty) {
      return remove(uid, record.job.id);
    }

    return put(uid, record);
  }

  Future<void> remove(String uid, String jobId) {
    return firestore.delete(CloudPaths.trackedJob(uid, jobId));
  }
}
