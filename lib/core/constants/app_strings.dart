abstract final class AppStrings {
  static const String appName = 'totalX';

  // Auth messages
  static const String invalidPhone = 'Enter a valid mobile number';
  static const String missingAuthKey =
      'MSG91 Auth Key is not configured. Pass MSG91_AUTH_KEY via --dart-define.';
  static const String missingWidgetId =
      'MSG91 Widget ID is not configured. Pass MSG91_WIDGET_ID via --dart-define.';
  static const String missingReqId =
      'OTP session expired. Please request a new verification code.';
  static const String otpSentSuccess = 'Verification code sent successfully.';
  static const String otpResentSuccess = 'Verification code resent successfully.';
  static const String otpVerificationFailed = 'Invalid or expired verification code.';
  static const String retry = 'Retry';

  // Error messages
  static const String networkError =
      'No internet connection. Please check your network and try again.';
  static const String timeoutError =
      'Request timed out. Please try again.';
  static const String storageError =
      'Unable to access local storage.';
  static const String genericError =
      'Something went wrong. Please try again.';
}
