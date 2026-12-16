import 'package:totalx/core/constants/app_strings.dart';

abstract final class Validators {
  static String? validateName(String? value) {
    return (value ?? '').trim().isEmpty ? AppStrings.enterNameError : null;
  }

  static String? validateAge(String? value) {
    final age = int.tryParse(value ?? '');
    if (age == null || age < 1 || age > 120) {
      return AppStrings.enterValidAgeError;
    }
    return null;
  }

  static String? validatePhone(String? value) {
    final trimmed = value?.trim() ?? '';
    final digitsOnly = trimmed.replaceAll(RegExp(r'\D'), '');
    if (digitsOnly.length < 7) {
      return 'Enter a valid mobile number';
    }
    return null;
  }

  static String? validateOtp(String? value, {int length = 6}) {
    if (!isValidOtp(value, length: length)) {
      return 'Enter a valid $length-digit code';
    }
    return null;
  }

  static bool isValidOtp(String? value, {int length = 6}) {
    final trimmed = value?.trim() ?? '';
    return trimmed.length == length && RegExp(r'^\d+$').hasMatch(trimmed);
  }
}
