import 'dart:async';
import 'dart:io';

import '../constants/app_strings.dart';
import 'app_exception.dart';

/// Maps raw exceptions into user-friendly error messages for ViewModels.
class ErrorHandler {
  ErrorHandler._();

  static String getMessage(Object error) {
    if (error is AppException) {
      return error.message;
    }
    if (error is SocketException || error is TimeoutException) {
      return AppStrings.networkError;
    }
    return AppStrings.genericError;
  }
}
