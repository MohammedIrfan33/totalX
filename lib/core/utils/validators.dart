import '../constants/app_constants.dart';
import '../constants/app_strings.dart';

/// Input validation helpers for forms.
class Validators {
  Validators._();

  static String? validatePhone(String? value) {
    final cleaned = (value ?? '').trim();
    if (!RegExp('^\\d{${AppConstants.phoneNumberLength}}\$').hasMatch(cleaned)) {
      return AppStrings.invalidPhoneError;
    }
    return null;
  }

  static String? validateOtp(String? value) {
    final cleaned = (value ?? '').trim();
    if (!RegExp('^\\d{${AppConstants.otpLength}}\$').hasMatch(cleaned)) {
      return AppStrings.invalidOtpError;
    }
    return null;
  }

  static String? validateName(String? value) {
    final cleaned = (value ?? '').trim();
    if (cleaned.length < 2) {
      return AppStrings.invalidNameError;
    }
    return null;
  }

  static String? validateAge(String? value) {
    final cleaned = (value ?? '').trim();
    final age = int.tryParse(cleaned);
    if (age == null || age < 1 || age > 120) {
      return AppStrings.invalidAgeError;
    }
    return null;
  }
}
