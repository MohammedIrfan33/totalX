import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:totalx/views/widgets/step_badge.dart';

void main() {
  testWidgets('StepBadge renders current and total steps', (tester) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(411.43, 911.24),
        builder: (_, _) => const MaterialApp(
          home: Scaffold(
            body: StepBadge(current: 1, total: 2),
          ),
        ),
      ),
    );

    expect(find.text('STEP 1 OF 2'), findsOneWidget);
  });
}
