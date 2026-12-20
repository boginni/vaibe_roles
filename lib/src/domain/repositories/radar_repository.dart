import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:job_radar_cloud/job_radar_cloud.dart';

abstract interface class RadarRepository {
  Future<Result<RadarStatus>> getStatus();

  Future<Result<RadarStatus>> setPaused({required bool isPaused});

  Future<Result<RadarStatus>> requestCheck();
}
