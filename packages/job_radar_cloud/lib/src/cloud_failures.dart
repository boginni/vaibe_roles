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

class FirebaseAuthFailure extends Failure {
  const FirebaseAuthFailure(this.code, super.stackTrace);

  final String code;

  bool get isInvalidCredentials => const {
    'INVALID_LOGIN_CREDENTIALS',
    'INVALID_PASSWORD',
    'EMAIL_NOT_FOUND',
  }.contains(code);

  bool get isEmailInUse => code == 'EMAIL_EXISTS';

  bool get isWeakPassword => code == 'WEAK_PASSWORD';

  bool get isInvalidEmail => code == 'INVALID_EMAIL' || code == 'MISSING_EMAIL';

  bool get isTooManyAttempts => code == 'TOO_MANY_ATTEMPTS_TRY_LATER';

  bool get isSessionExpired => const {
    'TOKEN_EXPIRED',
    'INVALID_REFRESH_TOKEN',
    'USER_DISABLED',
    'USER_NOT_FOUND',
  }.contains(code);

  @override
  bool get isFatal => false;

  @override
  String toString() => 'FirebaseAuthFailure: $code';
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
