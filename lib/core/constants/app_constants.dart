/// Application-wide numeric and configuration constants.
class AppConstants {
  AppConstants._();

  /// Age threshold used to classify users into Older (> 60) vs Younger (<= 60).
  static const int ageThreshold = 60;

  /// Number of user records fetched per lazy-loading batch.
  static const int pageSize = 10;

  /// Expected OTP length for MSG91 verification.
  static const int otpLength = 4;

  /// Expected 10-digit mobile number length (without country code).
  static const int phoneNumberLength = 10;

  /// Default country code for MSG91 mobile authentication.
  static const String defaultCountryCode = '91';

  /// HTTP request timeout duration in seconds.
  static const int apiTimeoutSeconds = 30;
}
