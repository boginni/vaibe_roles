import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:job_radar_cloud/job_radar_cloud.dart';

abstract interface class CandidateProfileRepository {
  Future<Result<CandidateProfile>> getProfile();

  Future<Result<void>> saveProfile(CandidateProfile profile);
}
