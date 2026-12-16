/// Configuration for MSG91 OTP Widget SDK.
abstract final class ApiConstants {
  static const Duration requestTimeout = Duration(seconds: 15);

  /// Pass via `--dart-define=MSG91_WIDGET_ID=...` or `--dart-define-from-file=.env.json`.
  static const String msg91WidgetId = String.fromEnvironment(
    'MSG91_WIDGET_ID',
    defaultValue: '',
  );

  /// Pass via `--dart-define=MSG91_AUTH_KEY=...` or `--dart-define-from-file=.env.json`.
  static const String msg91AuthKey = String.fromEnvironment(
    'MSG91_AUTH_KEY',
    defaultValue: '',
  );
}
