import 'package:custom_go_router/custom_go_router.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter/widgets.dart';

import '../shell/shell_routes.dart';
import 'routes/email_verification_route.dart';
import 'routes/one_time_code_route.dart';
import 'routes/password_recovery_route.dart';
import 'routes/sign_in_route.dart';
import 'routes/sign_up_route.dart';

class AppAuthNavigator implements AuthNavigator {
  const AppAuthNavigator();

  @override
  void openSignIn(BuildContext context) => context.goToRoute(SignInRoute());

  @override
  void openSignUp(BuildContext context) => context.pushRoute(SignUpRoute());

  @override
  void openPasswordRecovery(BuildContext context) =>
      context.pushRoute(PasswordRecoveryRoute());

  @override
  void openOneTimeCode(BuildContext context) =>
      context.pushRoute(OneTimeCodeRoute());

  @override
  void openEmailVerification(BuildContext context) =>
      context.goToRoute(EmailVerificationRoute());

  @override
  void openHome(BuildContext context, AuthUserEntity user) =>
      context.goToRoute(ShellRoute());
}
