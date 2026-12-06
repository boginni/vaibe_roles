import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:job_radar_cloud/job_radar_cloud.dart';

import '../../domain/dto/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_session_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthSessionDatasource datasource;

  const AuthRepositoryImpl(this.datasource);

  @override
  Future<Result<UserEntity?>> currentUser() async {
    try {
      final session = await datasource.current();

      return Result.success(session == null ? null : _user(session));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<UserEntity>> signIn(String email, String password) async {
    try {
      return Result.success(_user(await datasource.signIn(email, password)));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<UserEntity>> signUp(String email, String password) async {
    try {
      return Result.success(_user(await datasource.signUp(email, password)));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<UserEntity>> continueAsGuest() async {
    try {
      return Result.success(_user(await datasource.signInAnonymously()));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<UserEntity>> upgradeGuest(
    String email,
    String password,
  ) async {
    try {
      return Result.success(
        _user(await datasource.linkEmailPassword(email, password)),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<void>> sendPasswordReset(String email) async {
    try {
      await datasource.sendPasswordReset(email);

      return const Result.success();
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<void>> signOut() async {
    try {
      await datasource.signOut();

      return const Result.success();
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  UserEntity _user(AuthSession session) {
    return UserEntity(uid: session.uid, email: session.email);
  }
}
