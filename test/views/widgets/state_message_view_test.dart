import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:totalx/views/widgets/state_message_view.dart';

void main() {
  testWidgets('StateMessageView displays icon, title, subtitle, and action',
      (tester) async {
    var tapped = false;

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(411.43, 911.24),
        builder: (_, _) => MaterialApp(
          home: Scaffold(
            body: StateMessageView(
              icon: Icons.error_outline,
              title: 'Unable to load',
              subtitle: 'Please try again',
              actionLabel: 'Retry',
              onAction: () => tapped = true,
              isError: true,
            ),
          ),
        ),
      ),
    );

    expect(find.byIcon(Icons.error_outline), findsOneWidget);
    expect(find.text('Unable to load'), findsOneWidget);
    expect(find.text('Please try again'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    expect(tapped, isTrue);
  });
}
