import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:totalx/main.dart';
import 'package:totalx/views/screens/mobile_login_screen.dart';
import 'package:totalx/views/screens/verify_code_screen.dart';
import 'package:totalx/views/screens/welcome_screen.dart';

void main() {
  testWidgets(
      'navigates from WelcomeScreen to MobileLoginScreen to VerifyCodeScreen',
      (tester) async {
    await tester.pumpWidget(const MyApp());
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
  });
}
