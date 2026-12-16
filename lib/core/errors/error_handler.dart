import 'dart:async';
import 'dart:io';

import 'package:totalx/core/constants/app_strings.dart';
import 'package:totalx/core/errors/app_exception.dart';

abstract final class ErrorHandler {
  static String getMessage(Object error) {
    if (error is AppException) {
      return error.message;
    }
    if (error is SocketException) {
      return AppStrings.networkError;
    }
    if (error is TimeoutException) {
      return AppStrings.timeoutError;
    }
    if (error is FormatException) {
      return AppStrings.genericError;
    }
    return AppStrings.genericError;
  }
}
