import 'package:job_radar_cloud/job_radar_cloud.dart';

class CloudProfileDatasource {
  const CloudProfileDatasource(this.firestore);

  final FirestoreClient firestore;

  Future<CandidateProfile> get(String uid) async {
    final document = await firestore.get(CloudPaths.profile(uid));

    return document == null
        ? const CandidateProfile()
        : CandidateProfile.fromFields(document.data);
  }

  Future<void> put(String uid, CandidateProfile profile) {
    return firestore.set(CloudPaths.profile(uid), profile.toFields());
  }
}
