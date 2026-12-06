class UserEntity {
  const UserEntity({
    required this.uid,
    required this.email,
  });

  final String uid;
  final String email;

  bool get isGuest => email.isEmpty;
}
