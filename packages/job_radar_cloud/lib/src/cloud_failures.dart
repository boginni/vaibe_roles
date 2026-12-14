import 'package:error_handler_with_result/error_handler_with_result.dart';

class CloudUnavailableFailure extends Failure {
  const CloudUnavailableFailure(this.message, super.stackTrace);

  final String message;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'CloudUnavailableFailure: $message';
}

class FirestoreFailure extends Failure {
  const FirestoreFailure(this.statusCode, this.message, super.stackTrace);

  final int statusCode;
  final String message;

  bool get isPermissionDenied => statusCode == 403;

  @override
  bool get isFatal => !isPermissionDenied;

  @override
  String toString() => 'FirestoreFailure($statusCode): $message';
}

class SignedOutFailure extends Failure {
  const SignedOutFailure(super.stackTrace);

  @override
  bool get isFatal => false;

  @override
  String toString() => 'SignedOutFailure';
}

class ReportedSourceFailure extends Failure {
  const ReportedSourceFailure(this.message, super.stackTrace);

  final String message;

  @override
  bool get isFatal => false;

  @override
  String toString() => message;
}
