import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:job_radar_cloud/job_radar_cloud.dart';

import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/candidate_profile_repository.dart';
import '../datasources/cloud_profile_datasource.dart';

class CandidateProfileRepositoryImpl implements CandidateProfileRepository {
  final CloudProfileDatasource cloud;
  final AuthRepository auth;

  const CandidateProfileRepositoryImpl(this.cloud, this.auth);

  @override
  Future<Result<CandidateProfile>> getProfile() async {
    try {
      return Result.success(await cloud.get(await _uid()));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<void>> saveProfile(CandidateProfile profile) async {
    try {
      await cloud.put(await _uid(), profile);

      return const Result.success();
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  Future<String> _uid() async {
    final result = await auth.requireUser();

    if (result.isFailure) {
      result.failure.throwError();
    }

    return result.success.uid;
  }
}
