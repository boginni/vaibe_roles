class AuthSession {
  const AuthSession({
    required this.uid,
    required this.email,
    required this.idToken,
    required this.refreshToken,
    required this.expiresAt,
  });

  final String uid;
  final String email;
  final String idToken;
  final String refreshToken;
  final DateTime expiresAt;

  bool get isAnonymous => email.isEmpty;

  bool isExpiredAt(DateTime now) =>
      !now.isBefore(expiresAt.subtract(const Duration(minutes: 5)));

  factory AuthSession.fromJson(Map<String, dynamic> json) {
    return AuthSession(
      uid: '${json['uid']}',
      email: json['email'] is String ? json['email'] as String : '',
      idToken: '${json['idToken']}',
      refreshToken: '${json['refreshToken']}',
      expiresAt:
          DateTime.tryParse('${json['expiresAt']}')?.toUtc() ??
          DateTime.utc(1970),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'email': email,
      'idToken': idToken,
      'refreshToken': refreshToken,
      'expiresAt': expiresAt.toUtc().toIso8601String(),
    };
  }
}
