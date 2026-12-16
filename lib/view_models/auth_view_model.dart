import 'package:flutter/foundation.dart';

import '../core/errors/error_handler.dart';
import '../core/services/msg91_auth_service.dart';

/// ViewModel managing mobile authentication and OTP verification state.
class AuthViewModel extends ChangeNotifier {
  final Msg91AuthService _authService;

  AuthViewModel({Msg91AuthService? authService})
      : _authService = authService ?? Msg91AuthService();

  bool _isLoading = false;
  bool _otpSent = false;
  bool _isAuthenticated = false;
  String? _errorMessage;
  String _phoneNumber = '';

  bool get isLoading => _isLoading;
  bool get otpSent => _otpSent;
  bool get isAuthenticated => _isAuthenticated;
  String? get errorMessage => _errorMessage;
  String get phoneNumber => _phoneNumber;

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> sendOtp(String phone) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _authService.sendOtp(phone);
      _phoneNumber = phone.trim();
      _otpSent = true;
      return true;
    } catch (e) {
      _errorMessage = ErrorHandler.getMessage(e);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> verifyOtp(String otp) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final verified = await _authService.verifyOtp(_phoneNumber, otp);
      _isAuthenticated = verified;
      return verified;
    } catch (e) {
      _errorMessage = ErrorHandler.getMessage(e);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void resetOtpStep() {
    _otpSent = false;
    _errorMessage = null;
    notifyListeners();
  }

  void logout() {
    _isAuthenticated = false;
    _otpSent = false;
    _phoneNumber = '';
    _errorMessage = null;
    notifyListeners();
  }
}
