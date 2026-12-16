import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:totalx/views/widgets/user_search_bar.dart';

void main() {
  testWidgets('UserSearchBar triggers onChanged, onClear, and onFilter',
      (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    var filtered = false;
    var cleared = false;
    String? searched;

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(411.43, 911.24),
        builder: (_, _) => MaterialApp(
          home: Scaffold(
            body: UserSearchBar(
              controller: controller,
              hasActiveFilter: true,
              onChanged: (v) => searched = v,
              onClear: () => cleared = true,
              onFilter: () => filtered = true,
            ),
          ),
        ),
      ),
    );

    expect(find.byIcon(Icons.close), findsNothing);

    await tester.enterText(find.byType(TextField), 'Martin');
    await tester.pump();
    expect(searched, 'Martin');
    expect(find.byIcon(Icons.close), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close));
    await tester.pump();
    expect(cleared, isTrue);
    expect(controller.text, isEmpty);

    await tester.tap(find.byIcon(Icons.filter_list));
    expect(filtered, isTrue);
  });
}
