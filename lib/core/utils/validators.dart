abstract final class Validators {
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
