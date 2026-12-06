import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/user_entity.dart';

abstract interface class AuthRepository {
  Future<Result<UserEntity?>> currentUser();

  Future<Result<UserEntity>> signIn(String email, String password);

  Future<Result<UserEntity>> signUp(String email, String password);

  Future<Result<UserEntity>> continueAsGuest();

  Future<Result<UserEntity>> upgradeGuest(String email, String password);

  Future<Result<void>> sendPasswordReset(String email);

  Future<Result<void>> signOut();
}
