import 'dart:async';
import 'dart:io';

import 'package:sendotp_flutter_sdk/sendotp_flutter_sdk.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:totalx/core/constants/api_constants.dart';
import 'package:totalx/core/constants/app_strings.dart';
import 'package:totalx/core/errors/app_exception.dart';

typedef OtpInitializer = void Function(String widgetId, String authToken);
typedef OtpAction = Future<Map<String, dynamic>?> Function(
  Map<String, dynamic> data,
);

class Msg91AuthService {
  Msg91AuthService({
    String? widgetId,
    String? authKey,
    OtpInitializer? initializeWidget,
    OtpAction? sendOtpCall,
    OtpAction? retryOtpCall,
    OtpAction? verifyOtpCall,
  })  : _widgetId = widgetId ?? ApiConstants.msg91WidgetId,
        _authKey = authKey ?? ApiConstants.msg91AuthKey,
        _initializeWidget = initializeWidget ?? OTPWidget.initializeWidget,
        _sendOtpCall = sendOtpCall ?? OTPWidget.sendOTP,
        _retryOtpCall = retryOtpCall ?? OTPWidget.retryOTP,
        _verifyOtpCall = verifyOtpCall ?? OTPWidget.verifyOTP;

  static const _isLoggedInKey = 'auth_is_logged_in';
  static const _phoneKey = 'auth_phone_number';

  final String _widgetId;
  final String _authKey;
  final OtpInitializer _initializeWidget;
  final OtpAction _sendOtpCall;
  final OtpAction _retryOtpCall;
  final OtpAction _verifyOtpCall;

  bool _isInitialized = false;
  String? _reqId;

  String? get reqId => _reqId;

  Future<void> sendOtp({
    required String countryCode,
    required String phoneNumber,
  }) async {
    _ensureInitialized();

    final mobile = _formatMobile(countryCode, phoneNumber);
    final response = await _execute(() => _sendOtpCall({'identifier': mobile}));

    final reqId = response['reqId']?.toString() ??
        response['message']?.toString();
    if (reqId == null || reqId.isEmpty) {
      throw const AuthException(AppStrings.genericError);
    }
    _reqId = reqId;
  }

  Future<void> verifyOtp({
    required String countryCode,
    required String phoneNumber,
    required String otp,
  }) async {
    _ensureInitialized();
    final currentReqId = _requireReqId();

    await _execute(
      () => _verifyOtpCall({
        'reqId': currentReqId,
        'otp': otp.trim(),
      }),
    );

    final mobile = _formatMobile(countryCode, phoneNumber);
    await _saveSession(mobile);
  }

  Future<void> resendOtp({
    required String countryCode,
    required String phoneNumber,
  }) async {
    _ensureInitialized();
    final currentReqId = _requireReqId();

    final response = await _execute(
      () => _retryOtpCall({'reqId': currentReqId}),
    );

    final nextReqId = response['reqId']?.toString();
    if (nextReqId != null && nextReqId.isNotEmpty) {
      _reqId = nextReqId;
    }
  }

  Future<bool> isLoggedIn() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_isLoggedInKey) ?? false;
    } catch (_) {
      throw const StorageException(AppStrings.storageError);
    }
  }

  Future<String?> getSavedPhone() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_phoneKey);
    } catch (_) {
      throw const StorageException(AppStrings.storageError);
    }
  }

  Future<void> logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_isLoggedInKey);
      await prefs.remove(_phoneKey);
      _reqId = null;
    } catch (_) {
      throw const StorageException(AppStrings.storageError);
    }
  }

  Future<void> _saveSession(String mobile) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_isLoggedInKey, true);
      await prefs.setString(_phoneKey, mobile);
    } catch (_) {
      throw const StorageException(AppStrings.storageError);
    }
  }

  void _ensureInitialized() {
    if (_widgetId.isEmpty) {
      throw const AuthException(AppStrings.missingWidgetId);
    }
    if (_authKey.isEmpty) {
      throw const AuthException(AppStrings.missingAuthKey);
    }
    if (!_isInitialized) {
      _initializeWidget(_widgetId, _authKey);
      _isInitialized = true;
    }
  }

  String _requireReqId() {
    final id = _reqId;
    if (id == null || id.isEmpty) {
      throw const AuthException(AppStrings.missingReqId);
    }
    return id;
  }

  String _formatMobile(String countryCode, String phoneNumber) {
    final codeDigits = countryCode.replaceAll(RegExp(r'\D'), '');
    final phoneDigits = phoneNumber.replaceAll(RegExp(r'\D'), '');
    return '$codeDigits$phoneDigits';
  }

  Future<Map<String, dynamic>> _execute(
    Future<Map<String, dynamic>?> Function() request,
  ) async {
    try {
      final response = await request().timeout(ApiConstants.requestTimeout);
      if (response == null) {
        throw const NetworkException(AppStrings.genericError);
      }

      final type = response['type']?.toString().toLowerCase();
      final message = response['message']?.toString();

      if (type == 'error') {
        throw AuthException(
          message?.isNotEmpty == true ? message! : AppStrings.otpVerificationFailed,
        );
      }

      return response;
    } on AppException {
      rethrow;
    } on SocketException {
      throw const NetworkException(AppStrings.networkError);
    } on TimeoutException {
      throw const NetworkException(AppStrings.timeoutError);
    } catch (_) {
      throw const NetworkException(AppStrings.genericError);
    }
  }
}
