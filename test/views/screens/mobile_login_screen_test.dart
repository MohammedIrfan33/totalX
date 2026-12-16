import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:totalx/views/screens/mobile_login_screen.dart';

void main() {
  group('MobileLoginScreen', () {
    testWidgets('defaults to +91 and opens country picker on tap',
        (tester) async {
      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(411.43, 911.24),
          builder: (_, _) => MaterialApp(
            home: MobileLoginScreen(
              onSendCode: (_) {},
            ),
          ),
        ),
      );

      expect(find.text('+91'), findsOneWidget);
      await tester.tap(find.text('+91'));
      await tester.pumpAndSettle();

      expect(find.text('Search country'), findsOneWidget);
    });

    testWidgets('shows validation snackbar when number is too short',
        (tester) async {
      String? sentNumber;

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(411.43, 911.24),
          builder: (_, _) => MaterialApp(
            home: MobileLoginScreen(
              onSendCode: (number) => sentNumber = number,
              onCountryTap: () {},
            ),
          ),
        ),
      );

      expect(find.text('STEP 1 OF 2'), findsOneWidget);
      await tester.enterText(find.byType(TextField), '123');
      final sendButton = find.text('Send code');
      await tester.ensureVisible(sendButton);
      await tester.tap(sendButton);
      await tester.pump();

      expect(find.text('Enter a valid mobile number'), findsOneWidget);
      expect(sentNumber, isNull);
    });

    testWidgets('calls onSendCode with +91 and number by default',
        (tester) async {
      String? sentNumber;

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(411.43, 911.24),
          builder: (_, _) => MaterialApp(
            home: MobileLoginScreen(
              onSendCode: (number) => sentNumber = number,
              onCountryTap: () {},
            ),
          ),
        ),
      );

      await tester.enterText(find.byType(TextField), '9876543210');
      final sendButton = find.text('Send code');
      await tester.ensureVisible(sendButton);
      await tester.tap(sendButton);
      await tester.pump();

      expect(sentNumber, '+919876543210');
    });
  });
}
