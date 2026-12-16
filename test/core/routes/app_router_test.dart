import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:totalx/core/services/msg91_auth_service.dart';
import 'package:totalx/main.dart';
import 'package:totalx/views/screens/home_screen.dart';
import 'package:totalx/views/screens/mobile_login_screen.dart';
import 'package:totalx/views/screens/verify_code_screen.dart';
import 'package:totalx/views/screens/welcome_screen.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
      'navigates Welcome -> MobileLogin -> VerifyCode -> Home using AuthViewModel',
      (tester) async {
    final mockService = Msg91AuthService(
      widgetId: 'test_widget',
      authKey: 'test_key',
      initializeWidget: (_, _) {},
      sendOtpCall: (_) async => {'type': 'success', 'message': 'req_123'},
      verifyOtpCall: (_) async => {'type': 'success'},
    );

    await tester.pumpWidget(MyApp(authService: mockService));
    await tester.pumpAndSettle();

    expect(find.byType(WelcomeScreen), findsOneWidget);

    final continueButton = find.text('Continue With Mobile Number');
    await tester.ensureVisible(continueButton);
    await tester.tap(continueButton);
    await tester.pumpAndSettle();

    expect(find.byType(MobileLoginScreen), findsOneWidget);

    await tester.enterText(find.byType(TextField), '5550001234');
    final sendButton = find.text('Send code');
    await tester.ensureVisible(sendButton);
    await tester.tap(sendButton);
    await tester.pumpAndSettle();

    expect(find.byType(VerifyCodeScreen), findsOneWidget);
    expect(find.text('+91 (•••) •••-1234.'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '123456');
    await tester.pump();
    final verifyButton = find.text('Verify code');
    await tester.ensureVisible(verifyButton);
    await tester.tap(verifyButton);
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
  });
}
