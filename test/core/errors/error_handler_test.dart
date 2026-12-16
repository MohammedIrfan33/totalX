import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:totalx/core/constants/app_strings.dart';
import 'package:totalx/core/errors/app_exception.dart';
import 'package:totalx/core/errors/error_handler.dart';

void main() {
  group('ErrorHandler', () {
    test('returns message for AppException subclasses', () {
      expect(
        ErrorHandler.getMessage(const AuthException('Invalid OTP')),
        'Invalid OTP',
      );
      expect(
        ErrorHandler.getMessage(const NetworkException('No connection')),
        'No connection',
      );
      expect(
        ErrorHandler.getMessage(const ValidationException('Bad input')),
        'Bad input',
      );
      expect(
        ErrorHandler.getMessage(const StorageException('Disk error')),
        'Disk error',
      );
    });

    test('maps SocketException and TimeoutException to user-friendly strings',
        () {
      expect(
        ErrorHandler.getMessage(const SocketException('Failed host lookup')),
        AppStrings.networkError,
      );
      expect(
        ErrorHandler.getMessage(TimeoutException('Timed out')),
        AppStrings.timeoutError,
      );
    });

    test('returns generic error for unknown exceptions', () {
      expect(ErrorHandler.getMessage(Exception('unknown')), AppStrings.genericError);
    });
  });
}
