import 'package:app_l10n/app_l10n.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter/widgets.dart';

AuthTextsEntity getAppAuthTexts(BuildContext context) {
  final l10n = context.l10n;

  return AuthTextsEntity(
    signIn: l10n.sign_in,
    createAccount: l10n.create_account,
    email: l10n.email,
    password: l10n.password,
    newPassword: l10n.new_password,
    confirmPassword: l10n.confirm_password,
    showPassword: l10n.show_password,
    hidePassword: l10n.hide_password,
    forgotPassword: l10n.forgot_password,
    iDoNotHaveAnAccount: l10n.i_do_not_have_an_account,
    iAlreadyHaveAnAccount: l10n.i_already_have_an_account,
    signInWithACode: l10n.sign_in_with_a_code,
    continueWithoutAnAccount: l10n.continue_without_an_account,
    createAnAccountToKeepYourData: l10n.create_an_account_to_keep_your_data,
    recoverPassword: l10n.recover_password,
    enterYourEmailToReceiveAResetLink:
        l10n.enter_your_email_to_receive_a_reset_link,
    sendLink: l10n.send_link,
    checkYourEmail: l10n.check_your_email,
    backToSignIn: l10n.back_to_sign_in,
    createANewPassword: l10n.create_a_new_password,
    saveNewPassword: l10n.save_new_password,
    passwordChanged: l10n.password_changed,
    yourPasswordWasChanged: l10n.your_password_was_changed,
    invalidLink: l10n.invalid_link,
    thisLinkIsInvalidOrHasExpired: l10n.this_link_is_invalid_or_has_expired,
    verifyYourEmail: l10n.verify_your_email,
    resendEmail: l10n.resend_email,
    emailSent: l10n.email_sent,
    iVerifiedMyEmail: l10n.i_verified_my_email,
    emailNotVerifiedYet: l10n.email_not_verified_yet,
    emailVerified: l10n.email_verified,
    yourEmailIsVerified: l10n.your_email_is_verified,
    continueToTheApp: l10n.continue_to_the_app,
    signOut: l10n.sign_out,
    signInToVerifyYourEmail: l10n.sign_in_to_verify_your_email,
    phoneNumber: l10n.phone_number,
    phoneNumberExample: l10n.phone_number_example,
    enterYourEmailToReceiveACode: l10n.enter_your_email_to_receive_a_code,
    enterYourPhoneNumberToReceiveACode:
        l10n.enter_your_phone_number_to_receive_a_code,
    sendCode: l10n.send_code,
    code: l10n.code,
    verifyCode: l10n.verify_code,
    resendCode: l10n.resend_code,
    codeSent: l10n.code_sent,
    useAnotherEmail: l10n.use_another_email,
    useAnotherPhoneNumber: l10n.use_another_phone_number,
    tryAgain: l10n.try_again,
    continueWithProvider: l10n.continue_with_x,
    ifXHasAnAccountWeSentAResetLink:
        l10n.if_x_has_an_account_we_sent_a_reset_link,
    openTheVerificationLinkSentToX: l10n.open_the_verification_link_sent_to_x,
    enterTheCodeSentToX: l10n.enter_the_code_sent_to_x,
    failure: (reason) => switch (reason) {
      AuthFailureReasonEnum.invalidCredentials => l10n.wrong_email_or_password,
      AuthFailureReasonEnum.emailAlreadyInUse =>
        l10n.this_email_already_has_an_account,
      AuthFailureReasonEnum.accountExistsWithAnotherProvider =>
        l10n.this_account_uses_another_sign_in_method,
      AuthFailureReasonEnum.weakPassword => l10n.this_password_is_too_weak,
      AuthFailureReasonEnum.invalidEmail => l10n.enter_a_valid_email,
      AuthFailureReasonEnum.invalidPhoneNumber =>
        l10n.enter_a_valid_phone_number,
      AuthFailureReasonEnum.invalidCode => l10n.this_code_is_incorrect,
      AuthFailureReasonEnum.expiredCode => l10n.this_code_has_expired,
      AuthFailureReasonEnum.tooManyAttempts =>
        l10n.too_many_attempts_try_again_later,
      AuthFailureReasonEnum.userDisabled => l10n.this_account_is_disabled,
      AuthFailureReasonEnum.sessionExpired => l10n.your_session_has_expired,
      AuthFailureReasonEnum.recentSignInRequired =>
        l10n.sign_in_again_to_continue,
      AuthFailureReasonEnum.cancelled => l10n.sign_in_cancelled,
      AuthFailureReasonEnum.serverUnavailable =>
        l10n.could_not_reach_the_server,
      AuthFailureReasonEnum.methodNotEnabled =>
        l10n.this_sign_in_method_is_not_available,
      AuthFailureReasonEnum.unknown => l10n.unknown_error,
    },
    fieldError: (error) => switch (error) {
      AuthFieldErrorEnum.invalidEmail => l10n.enter_a_valid_email,
      AuthFieldErrorEnum.invalidPhoneNumber => l10n.enter_a_valid_phone_number,
      AuthFieldErrorEnum.passwordCannotBeEmpty => l10n.password_cannot_be_empty,
      AuthFieldErrorEnum.passwordTooShort =>
        l10n.password_must_have_at_least_x_characters(
          const AuthFieldsFormat().minimumPasswordLength,
        ),
      AuthFieldErrorEnum.passwordsDoNotMatch => l10n.passwords_do_not_match,
      AuthFieldErrorEnum.codeCannotBeEmpty => l10n.code_cannot_be_empty,
    },
  );
}
