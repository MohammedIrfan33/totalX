import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:totalx/views/widgets/otp_field.dart';

void main() {
  testWidgets('OtpField renders 6 boxes, filters digits, and fires callbacks',
      (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    String? changed;
    String? completed;

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(411.43, 911.24),
        builder: (_, _) => MaterialApp(
          home: Scaffold(
            body: OtpField(
              controller: controller,
              onChanged: (value) => changed = value,
              onCompleted: (value) => completed = value,
            ),
          ),
        ),
      ),
    );

    await tester.enterText(find.byType(TextField), '12ab345678');
    await tester.pump();

    expect(controller.text, '123456');
    expect(changed, '123456');
    expect(completed, '123456');
    for (final digit in ['1', '2', '3', '4', '5', '6']) {
      expect(find.text(digit), findsOneWidget);
    }
  });
}
