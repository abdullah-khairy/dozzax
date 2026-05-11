import 'package:flutter/material.dart';
import 'package:dozzax/l10n/app_localizations.dart';

extension StringLocalization on String {
  /// ترجمة النص باستخدام BuildContext
  /// مثال: 'Email'.tr(context)
  String tr(BuildContext context) {
    final localizations = AppLocalizations.of(context);

    // خريطة مفاتيح الترجمة
    switch (this) {
      // Auth related
      case 'Email':
        return localizations.email;
      case 'password':
        return localizations.password;
      case 'conform password':
        return localizations.confirmPassword;
      case 'Login':
        return localizations.login;
      case 'Sign up':
        return localizations.signUp;
      case 'please_enter_email':
        return localizations.pleaseEnterEmail;
      case 'invalid_email':
        return localizations.invalidEmail;
      case 'please_enter_password':
        return localizations.pleaseEnterPassword;
      case 'password_min_length':
        return localizations.passwordMinLength;
      case 'please_confirm_password':
        return localizations.pleaseConfirmPassword;
      case 'passwords_not_match':
        return localizations.passwordsNotMatch;
      case 'have account':
        return localizations.haveAccount;
      case 'Create Account':
        return localizations.createAccount;
      case 'from_dozza_x':
        return localizations.fromDozzaX;
      case 'no_internet_connection':
        return localizations.noInternetConnection;
      case 'check_internet_connection':
        return localizations.checkInternetConnection;
      default:
        return this;
    }
  }
}
