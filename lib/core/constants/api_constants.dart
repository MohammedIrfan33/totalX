/// API endpoints and configuration for MSG91 mobile authentication.
class ApiConstants {
  ApiConstants._();

  static const String msg91BaseUrl = 'https://control.msg91.com/api/v5';
  static const String sendOtpEndpoint = '/otp';
  static const String verifyOtpEndpoint = '/otp/verify';

  /// Pass via `--dart-define=MSG91_AUTH_KEY=your_key` at build/run time.
  static const String msg91AuthKey = String.fromEnvironment(
    'MSG91_AUTH_KEY',
    defaultValue: '',
  );

  /// Pass via `--dart-define=MSG91_TEMPLATE_ID=your_template_id` at build/run time.
  static const String msg91TemplateId = String.fromEnvironment(
    'MSG91_TEMPLATE_ID',
    defaultValue: '',
  );
}
