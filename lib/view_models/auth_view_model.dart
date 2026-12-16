import 'package:flutter/foundation.dart';
import 'package:totalx/core/errors/error_handler.dart';
import 'package:totalx/core/services/msg91_auth_service.dart';

class AuthViewModel extends ChangeNotifier {
  AuthViewModel(this._authService);

  final Msg91AuthService _authService;

  bool _isLoading = false;
  String? _errorMessage;
  bool _isAuthenticated = false;
  String _countryCode = '+91';
  String _phoneNumber = '';

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _isAuthenticated;
  String get countryCode => _countryCode;
  String get phoneNumber => _phoneNumber;

  Future<void> checkSession() async {
    try {
      _isAuthenticated = await _authService.isLoggedIn();
      notifyListeners();
    } catch (e) {
      _errorMessage = ErrorHandler.getMessage(e);
      notifyListeners();
    }
  }

  Future<bool> sendOtp({
    required String countryCode,
    required String phoneNumber,
  }) async {
    _countryCode = countryCode;
    _phoneNumber = phoneNumber.trim();
    return _runAuthAction(
      () => _authService.sendOtp(
        countryCode: _countryCode,
        phoneNumber: _phoneNumber,
      ),
    );
  }

  Future<bool> verifyOtp(String otp) async {
    final success = await _runAuthAction(
      () => _authService.verifyOtp(
        countryCode: _countryCode,
        phoneNumber: _phoneNumber,
        otp: otp,
      ),
    );
    if (success) {
      _isAuthenticated = true;
      notifyListeners();
    }
    return success;
  }

  Future<bool> resendOtp() async {
    return _runAuthAction(
      () => _authService.resendOtp(
        countryCode: _countryCode,
        phoneNumber: _phoneNumber,
      ),
    );
  }

  Future<void> logout() async {
    await _runAuthAction(() async {
      await _authService.logout();
      _isAuthenticated = false;
      _phoneNumber = '';
    });
  }

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  Future<bool> _runAuthAction(Future<void> Function() action) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await action();
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = ErrorHandler.getMessage(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}
