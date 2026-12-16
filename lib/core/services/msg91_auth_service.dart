import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../constants/api_constants.dart';
import '../constants/app_constants.dart';
import '../constants/app_strings.dart';
import '../errors/app_exception.dart';

/// Service for MSG91 mobile OTP authentication.
class Msg91AuthService {
  final http.Client _client;

  Msg91AuthService({http.Client? client}) : _client = client ?? http.Client();

  String _formatPhone(String phone) =>
      '${AppConstants.defaultCountryCode}${phone.trim()}';

  /// Sends an OTP to [phoneNumber] via MSG91.
  Future<void> sendOtp(String phoneNumber) async {
    if (ApiConstants.msg91AuthKey.isEmpty) {
      // Local fallback when MSG91_AUTH_KEY is not configured via --dart-define.
      await Future<void>.delayed(const Duration(milliseconds: 500));
      return;
    }

    final uri = Uri.parse(
      '${ApiConstants.msg91BaseUrl}${ApiConstants.sendOtpEndpoint}',
    ).replace(
      queryParameters: {
        'template_id': ApiConstants.msg91TemplateId,
        'mobile': _formatPhone(phoneNumber),
      },
    );

    try {
      final response = await _client
          .post(
            uri,
            headers: {
              'authkey': ApiConstants.msg91AuthKey,
              'Content-Type': 'application/json',
            },
          )
          .timeout(const Duration(seconds: AppConstants.apiTimeoutSeconds));

      final body = jsonDecode(response.body) as Map<String, dynamic>;
      if (response.statusCode != 200 || body['type'] == 'error') {
        throw AuthException(
          (body['message'] as String?) ?? AppStrings.genericError,
        );
      }
    } on SocketException {
      throw const NetworkException(AppStrings.networkError);
    } on TimeoutException {
      throw const NetworkException(AppStrings.networkError);
    } on AppException {
      rethrow;
    } catch (_) {
      throw const AuthException(AppStrings.genericError);
    }
  }

  /// Verifies the [otp] for [phoneNumber] via MSG91.
  Future<bool> verifyOtp(String phoneNumber, String otp) async {
    if (ApiConstants.msg91AuthKey.isEmpty) {
      await Future<void>.delayed(const Duration(milliseconds: 500));
      if (otp.trim().length != AppConstants.otpLength) {
        throw const AuthException(AppStrings.invalidOtpError);
      }
      return true;
    }

    final uri = Uri.parse(
      '${ApiConstants.msg91BaseUrl}${ApiConstants.verifyOtpEndpoint}',
    ).replace(
      queryParameters: {
        'otp': otp.trim(),
        'mobile': _formatPhone(phoneNumber),
      },
    );

    try {
      final response = await _client
          .get(
            uri,
            headers: {'authkey': ApiConstants.msg91AuthKey},
          )
          .timeout(const Duration(seconds: AppConstants.apiTimeoutSeconds));

      final body = jsonDecode(response.body) as Map<String, dynamic>;
      if (response.statusCode != 200 || body['type'] == 'error') {
        throw AuthException(
          (body['message'] as String?) ?? AppStrings.invalidOtpError,
        );
      }
      return true;
    } on SocketException {
      throw const NetworkException(AppStrings.networkError);
    } on TimeoutException {
      throw const NetworkException(AppStrings.networkError);
    } on AppException {
      rethrow;
    } catch (_) {
      throw const AuthException(AppStrings.genericError);
    }
  }
}
