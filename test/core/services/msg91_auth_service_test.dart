import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:totalx/core/errors/app_exception.dart';
import 'package:totalx/core/services/msg91_auth_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Msg91AuthService (OTPWidget SDK)', () {
    test('initializes widget once and sends OTP with formatted identifier',
        () async {
      var initCount = 0;
      Map<String, dynamic>? sentPayload;

      final service = Msg91AuthService(
        widgetId: 'test_widget',
        authKey: 'test_key',
        initializeWidget: (widgetId, authToken) {
          initCount++;
          expect(widgetId, 'test_widget');
          expect(authToken, 'test_key');
        },
        sendOtpCall: (data) async {
          sentPayload = data;
          return {'type': 'success', 'message': 'req_12345'};
        },
      );

      await service.sendOtp(countryCode: '+91', phoneNumber: '9876543210');
      await service.sendOtp(countryCode: '+91', phoneNumber: '9876543210');

      expect(initCount, 1);
      expect(sentPayload, {'identifier': '919876543210'});
      expect(service.reqId, 'req_12345');
    });

    test('throws AuthException when widgetId or authKey is missing', () async {
      final service = Msg91AuthService(
        widgetId: '',
        authKey: 'test_key',
        initializeWidget: (_, _) {},
      );

      expect(
        () => service.sendOtp(countryCode: '+91', phoneNumber: '9876543210'),
        throwsA(isA<AuthException>()),
      );
    });

    test('verifyOtp uses stored reqId and saves session on success', () async {
      Map<String, dynamic>? verifyPayload;

      final service = Msg91AuthService(
        widgetId: 'test_widget',
        authKey: 'test_key',
        initializeWidget: (_, _) {},
        sendOtpCall: (_) async => {'type': 'success', 'message': 'req_999'},
        verifyOtpCall: (data) async {
          verifyPayload = data;
          return {'type': 'success', 'message': 'OTP verified'};
        },
      );

      await service.sendOtp(countryCode: '+91', phoneNumber: '9876543210');
      await service.verifyOtp(
        countryCode: '+91',
        phoneNumber: '9876543210',
        otp: '123456',
      );

      expect(verifyPayload, {'reqId': 'req_999', 'otp': '123456'});
      expect(await service.isLoggedIn(), isTrue);
      expect(await service.getSavedPhone(), '919876543210');

      await service.logout();
      expect(await service.isLoggedIn(), isFalse);
      expect(service.reqId, isNull);
    });

    test('throws AuthException when SDK returns type error', () async {
      final service = Msg91AuthService(
        widgetId: 'test_widget',
        authKey: 'test_key',
        initializeWidget: (_, _) {},
        sendOtpCall: (_) async => {'type': 'success', 'message': 'req_999'},
        verifyOtpCall: (_) async => {
          'type': 'error',
          'message': 'OTP not match',
        },
      );

      await service.sendOtp(countryCode: '+91', phoneNumber: '9876543210');

      expect(
        () => service.verifyOtp(
          countryCode: '+91',
          phoneNumber: '9876543210',
          otp: '000000',
        ),
        throwsA(
          isA<AuthException>().having((e) => e.message, 'message', 'OTP not match'),
        ),
      );
    });

    test('resendOtp calls retryOTP with reqId and handles SocketException',
        () async {
      final service = Msg91AuthService(
        widgetId: 'test_widget',
        authKey: 'test_key',
        initializeWidget: (_, _) {},
        sendOtpCall: (_) async => {'type': 'success', 'message': 'req_999'},
        retryOtpCall: (_) async => throw const SocketException('No internet'),
      );

      await service.sendOtp(countryCode: '+91', phoneNumber: '9876543210');

      expect(
        () => service.resendOtp(countryCode: '+91', phoneNumber: '9876543210'),
        throwsA(isA<NetworkException>()),
      );
    });
  });
}
