import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:totalx/views/screens/welcome_screen.dart';

void main() {
  testWidgets('WelcomeScreen renders content and triggers onContinue',
      (tester) async {
    var continued = false;

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(411.43, 911.24),
        builder: (_, _) => MaterialApp(
          home: WelcomeScreen(
            onContinue: () => continued = true,
            onTerms: () {},
            onPrivacy: () {},
          ),
        ),
      ),
    );

    expect(find.text('Login or create an Account'), findsOneWidget);
    expect(find.text('Welcome\nTOTAL-X'), findsOneWidget);
    final button = find.text('Continue With Mobile Number');
    expect(button, findsOneWidget);

    await tester.ensureVisible(button);
    await tester.tap(button);
    expect(continued, isTrue);
  });
}
