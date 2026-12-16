import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:totalx/views/widgets/phone_field.dart';

void main() {
  testWidgets('PhoneField displays country code, handles tap and input',
      (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    var countryTapped = false;

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(411.43, 911.24),
        builder: (_, _) => MaterialApp(
          home: Scaffold(
            body: PhoneField(
              controller: controller,
              countryCode: '+91',
              onCountryTap: () => countryTapped = true,
            ),
          ),
        ),
      ),
    );

    expect(find.text('+91'), findsOneWidget);
    await tester.tap(find.text('+91'));
    expect(countryTapped, isTrue);

    await tester.enterText(find.byType(TextField), '9876543210');
    expect(controller.text, '9876543210');
  });
}
