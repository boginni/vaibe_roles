import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:job_radar_cloud/job_radar_cloud.dart';

import '../../domain/dto/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthSessionRepository session;

  const AuthRepositoryImpl(this.session);

  @override
  Future<Result<UserEntity?>> currentUser() async {
    final result = await session.currentUser();

    if (result.isFailure) {
      return Result.failure(result.failure);
    }

    final user = result.success;

    return Result.success(
      user == null ? null : UserEntity(uid: user.id, email: user.email),
    );
  }

  @override
  Future<Result<UserEntity>> requireUser() async {
    final result = await currentUser();

    if (result.isFailure) {
      return Result.failure(result.failure);
    }

    final user = result.success;

    return user == null
        ? Result.failure(SignedOutFailure(StackTrace.current))
        : Result.success(user);
  }

  @override
  Future<Result<void>> signOut() => session.signOut();
}
