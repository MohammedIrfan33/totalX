sealed class AppException implements Exception {
  const AppException(this.message, {this.code});

  final String message;
  final String? code;

  @override
  String toString() => message;
}

final class NetworkException extends AppException {
  const NetworkException(super.message, {super.code});
}

final class AuthException extends AppException {
  const AuthException(super.message, {super.code});
}

final class ValidationException extends AppException {
  const ValidationException(super.message, {super.code});
}

final class StorageException extends AppException {
  const StorageException(super.message, {super.code});
}

enum LocationIssue {
  serviceDisabled,
  permissionDenied,
  permissionDeniedForever,
  fetchFailed,
}

final class LocationException extends AppException {
  const LocationException(
    super.message, {
    required this.issue,
    super.code,
  });

  final LocationIssue issue;
}
