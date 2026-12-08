import 'dart:async';

import 'package:app_template/src/domain/dto/entities/user_entity.dart';
import 'package:app_template/src/domain/repositories/auth_repository.dart';
import 'package:app_template/src/ui/sign_in/sign_in_controller.dart';
import 'package:app_template/src/ui/sign_in/sign_in_mode_enum.dart';
import 'package:app_template/src/ui/sign_in/sign_in_page.dart';
import 'package:app_template/src/ui/sign_in/sign_in_store.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../material_app_testing.dart';

class FakeAuthRepository extends Fake implements AuthRepository {
  final calls = <String>[];

  Future<Result<UserEntity>> _pending(String call) {
    calls.add(call);

    return Completer<Result<UserEntity>>().future;
  }

  @override
  Future<Result<UserEntity>> continueAsGuest() => _pending('guest');

  @override
  Future<Result<UserEntity>> upgradeGuest(String email, String password) =>
      _pending('upgrade $email');

  @override
  Future<Result<UserEntity>> signUp(String email, String password) =>
      _pending('signUp $email');
}

void main() {
  Future<FakeAuthRepository> pump(
    WidgetTester tester,
    SignInModeEnum mode,
  ) async {
    final repository = FakeAuthRepository();

    await tester.pumpWidget(
      MaterialAppTesting(
        builder: (context) => SignInPage(
          controller: SignInController(
            repository,
            store: SignInStore(mode: mode),
          ),
        ),
      ),
    );

    return repository;
  }

  testWidgets(
    'given the sign-in screen '
    'when continuing without an account '
    'then signs in as a guest',
    (tester) async {
      final repository = await pump(tester, SignInModeEnum.signIn);

      await tester.ensureVisible(find.text('Continue without an account'));
      await tester.tap(find.text('Continue without an account'));
      await tester.pump();

      expect(repository.calls, ['guest']);
    },
  );

  testWidgets(
    'given a guest upgrading '
    'when they create an account '
    'then links the email to the guest account, with no guest button or '
    'switch to sign in',
    (tester) async {
      final repository = await pump(tester, SignInModeEnum.upgradeGuest);

      expect(find.text('Continue without an account'), findsNothing);
      expect(find.text('I already have an account'), findsNothing);

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'ana@example.com');
      await tester.enterText(fields.at(1), 'secret123');
      await tester.tap(find.widgetWithText(FilledButton, 'Create account'));
      await tester.pump();

      expect(repository.calls, ['upgrade ana@example.com']);
    },
  );

  testWidgets(
    'given the create account screen '
    'when submitted with an invalid email and a short password '
    'then shows both field errors from the store and calls nothing',
    (tester) async {
      final repository = await pump(tester, SignInModeEnum.createAccount);

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'ana');
      await tester.enterText(fields.at(1), '123');
      await tester.tap(find.widgetWithText(FilledButton, 'Create account'));
      await tester.pump();

      expect(find.text('Enter a valid email'), findsOneWidget);
      expect(
        find.text('The password must have at least 6 characters'),
        findsOneWidget,
      );
      expect(repository.calls, isEmpty);
    },
  );
}
