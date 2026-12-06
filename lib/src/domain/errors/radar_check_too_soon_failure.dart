import 'package:error_handler_with_result/error_handler_with_result.dart';

class RadarCheckTooSoonFailure extends Failure {
  const RadarCheckTooSoonFailure(this.nextAllowedAt, super.stackTrace);

  final DateTime? nextAllowedAt;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'RadarCheckTooSoonFailure: next allowed $nextAllowedAt';
}
