import 'package:app_l10n/app_l10n.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';
import 'package:custom_go_router/custom_go_router.dart';
import 'package:go_router/go_router.dart' hide ShellRoute;
import 'package:job_radar_cloud/job_radar_cloud.dart';

import '../app/extensions/context_extensions.dart';
import '../shell/shell_routes.dart';
import 'sign_in_controller.dart';
import 'sign_in_store.dart';

class SignInPage extends StatefulWidget {
  const SignInPage({
    super.key,
    required this.controller,
  });

  final SignInController controller;

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  SignInController get controller => widget.controller;

  SignInStore get store => controller.store;

  @override
  void dispose() {
    store.dispose();
    super.dispose();
  }

  String? _errorText(
    SignInStoreState state,
    SignInFieldErrorEnum error,
  ) {
    if (!state.errors.contains(error)) {
      return null;
    }

    return switch (error) {
      SignInFieldErrorEnum.invalidEmail => context.l10n.enter_a_valid_email,
      SignInFieldErrorEnum.passwordTooShort =>
        context.l10n.password_must_have_at_least_6_characters,
    };
  }

  Future<void> onSubmit() async {
    if (!controller.validate()) {
      return;
    }

    final result = await controller.submit();

    if (!mounted) {
      return;
    }

    if (result.isFailure) {
      _showFailure(result.failure);
      return;
    }

    _leave();
  }

  void _leave() {
    if (store.state.mode == SignInModeEnum.upgradeGuest) {
      context.pop(true);
      return;
    }

    context.goToRoute(ShellRoute());
  }

  Future<void> onContinueAsGuest() async {
    final result = await controller.continueAsGuest();

    if (!mounted) {
      return;
    }

    if (result.isFailure) {
      _showFailure(result.failure);
      return;
    }

    _leave();
  }

  Future<void> onForgotPassword() async {
    if (!controller.validateEmail()) {
      _showMessage(context.l10n.enter_a_valid_email);
      return;
    }

    final email = controller.email;
    final result = await controller.sendPasswordReset();

    if (!mounted) {
      return;
    }

    if (result.isFailure) {
      _showFailure(result.failure);
      return;
    }

    _showMessage(context.l10n.password_reset_email_sent_to_x(email));
  }

  void _showFailure(Failure failure) {
    final l10n = context.l10n;

    _showMessage(switch (failure) {
      FirebaseAuthFailure(isInvalidCredentials: true) =>
        l10n.wrong_email_or_password,
      FirebaseAuthFailure(isEmailInUse: true) =>
        l10n.this_email_already_has_an_account,
      FirebaseAuthFailure(isWeakPassword: true) =>
        l10n.password_must_have_at_least_6_characters,
      FirebaseAuthFailure(isInvalidEmail: true) => l10n.enter_a_valid_email,
      FirebaseAuthFailure(isTooManyAttempts: true) =>
        l10n.too_many_attempts_try_again_later,
      CloudUnavailableFailure() => l10n.could_not_reach_the_server,
      _ => l10n.unknown_error,
    });

    if (failure is! FirebaseAuthFailure &&
        failure is! CloudUnavailableFailure) {
      failure.throwError();
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: ValueListenableBuilder(
        valueListenable: store,
        builder: (context, state, child) {
          final isBusy = state is SignInStoreSubmittingState;
          final isSignIn = state.mode == SignInModeEnum.signIn;
          final isUpgrade = state.mode == SignInModeEnum.upgradeGuest;

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.all(24),
                children: [
                  Text(
                    isSignIn
                        ? context.l10n.sign_in
                        : context.l10n.create_account,
                    style: context.textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isUpgrade
                        ? context.l10n.create_an_account_to_keep_your_saved_jobs
                        : context.l10n.sign_in_to_see_the_shared_radar,
                    style: context.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 24),
                  TextFormField(
                    controller: store.emailController,
                    autofocus: true,
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: context.l10n.email,
                      errorText: _errorText(
                        state,
                        SignInFieldErrorEnum.invalidEmail,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: store.passwordController,
                    obscureText: true,
                    autofillHints: [
                      if (isSignIn)
                        AutofillHints.password
                      else
                        AutofillHints.newPassword,
                    ],
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => isBusy ? null : onSubmit(),
                    decoration: InputDecoration(
                      labelText: context.l10n.password,
                      errorText: _errorText(
                        state,
                        SignInFieldErrorEnum.passwordTooShort,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: isBusy ? null : onSubmit,
                    child: Text(
                      isSignIn
                          ? context.l10n.sign_in
                          : context.l10n.create_account,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (!isUpgrade)
                    TextButton(
                      onPressed: isBusy ? null : controller.toggleMode,
                      child: Text(
                        isSignIn
                            ? context.l10n.i_dont_have_an_account
                            : context.l10n.i_already_have_an_account,
                      ),
                    ),
                  if (isSignIn)
                    TextButton(
                      onPressed: isBusy ? null : onForgotPassword,
                      child: Text(context.l10n.forgot_password),
                    ),
                  if (!isUpgrade) ...[
                    const Divider(height: 32),
                    OutlinedButton.icon(
                      onPressed: isBusy ? null : onContinueAsGuest,
                      icon: const Icon(Icons.person_outline),
                      label: Text(context.l10n.continue_without_an_account),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
