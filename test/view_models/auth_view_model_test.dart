import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:totalx/core/services/msg91_auth_service.dart';
import 'package:totalx/view_models/auth_view_model.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('AuthViewModel', () {
    test('sendOtp and verifyOtp update state and authenticate user', () async {
      final service = Msg91AuthService(
        widgetId: 'test_widget',
        authKey: 'test_key',
        initializeWidget: (_, _) {},
        sendOtpCall: (_) async => {'type': 'success', 'message': 'req_123'},
        verifyOtpCall: (_) async => {'type': 'success'},
      );

      final vm = AuthViewModel(service);

      final sent = await vm.sendOtp(
        countryCode: '+91',
        phoneNumber: '9876543210',
      );
      expect(sent, isTrue);
      expect(vm.isLoading, isFalse);
      expect(vm.errorMessage, isNull);
      expect(vm.countryCode, '+91');
      expect(vm.phoneNumber, '9876543210');

      final verified = await vm.verifyOtp('123456');
      expect(verified, isTrue);
      expect(vm.isAuthenticated, isTrue);

      await vm.logout();
      expect(vm.isAuthenticated, isFalse);
    });

    test('sets errorMessage and returns false on failure', () async {
      final service = Msg91AuthService(
        widgetId: 'test_widget',
        authKey: 'bad_key',
        initializeWidget: (_, _) {},
        sendOtpCall: (_) async => {
          'type': 'error',
          'message': 'Invalid authkey',
        },
      );

      final vm = AuthViewModel(service);
      final sent = await vm.sendOtp(
        countryCode: '+91',
        phoneNumber: '9876543210',
      );

      expect(sent, isFalse);
      expect(vm.isLoading, isFalse);
      expect(vm.errorMessage, 'Invalid authkey');

      vm.clearError();
      expect(vm.errorMessage, isNull);
    });
  });
}
