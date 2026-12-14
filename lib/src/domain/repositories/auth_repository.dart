import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/user_entity.dart';

abstract interface class AuthRepository {
  Future<Result<UserEntity?>> currentUser();

  Future<Result<UserEntity>> requireUser();

  Future<Result<void>> signOut();
}
