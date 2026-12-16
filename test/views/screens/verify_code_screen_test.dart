import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:totalx/views/screens/verify_code_screen.dart';
import 'package:totalx/views/widgets/app_button.dart';

void main() {
  group('VerifyCodeScreen', () {
    testWidgets('renders step 2, masked phone, and enables verify on 6 digits',
        (tester) async {
      String? verifiedCode;
      var resent = false;

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(411.43, 911.24),
          builder: (_, _) => MaterialApp(
            home: VerifyCodeScreen(
              countryCode: '+1',
              phoneNumber: '5550001234',
              onVerify: (code) => verifiedCode = code,
              onResend: () => resent = true,
            ),
          ),
        ),
      );

      expect(find.text('STEP 2 OF 2'), findsOneWidget);
      expect(find.text('+1 (•••) •••-1234.'), findsOneWidget);

      var button = tester.widget<AppButton>(find.byType(AppButton));
      expect(button.onPressed, isNull);

      await tester.enterText(find.byType(TextField), '123456');
      await tester.pump();

      button = tester.widget<AppButton>(find.byType(AppButton));
      expect(button.onPressed, isNotNull);

      final verifyButton = find.text('Verify code');
      await tester.ensureVisible(verifyButton);
      await tester.tap(verifyButton);
      expect(verifiedCode, '123456');

      final resendButton = find.text('Resend code');
      await tester.ensureVisible(resendButton);
      await tester.tap(resendButton);
      expect(resent, isTrue);
    });
  });
}
