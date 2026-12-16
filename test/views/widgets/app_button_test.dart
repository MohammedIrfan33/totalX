import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:totalx/views/widgets/app_button.dart';

Widget _wrap(Widget child) {
  return ScreenUtilInit(
    designSize: const Size(411.43, 911.24),
    builder: (_, _) => MaterialApp(home: Scaffold(body: child)),
  );
}

void main() {
  group('AppButton', () {
    testWidgets('renders label and triggers onPressed when enabled',
        (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        _wrap(
          AppButton(
            label: 'Send code',
            onPressed: () => tapped = true,
          ),
        ),
      );

      expect(find.text('Send code'), findsOneWidget);
      await tester.tap(find.byType(TextButton));
      expect(tapped, isTrue);
    });

    testWidgets('does not trigger onPressed when disabled', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const AppButton(
            label: 'Verify code',
            variant: AppButtonVariant.soft,
            onPressed: null,
          ),
        ),
      );

      final button = tester.widget<TextButton>(find.byType(TextButton));
      expect(button.onPressed, isNull);
    });

    testWidgets('renders outline variant', (tester) async {
      await tester.pumpWidget(
        _wrap(
          AppButton(
            label: 'Outline',
            variant: AppButtonVariant.outline,
            onPressed: () {},
          ),
        ),
      );

      expect(find.text('Outline'), findsOneWidget);
    });
  });
}
