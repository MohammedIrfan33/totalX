import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:totalx/views/widgets/user_search_bar.dart';

void main() {
  testWidgets('UserSearchBar triggers onChanged and onFilter', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    var filtered = false;
    String? searched;

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(411.43, 911.24),
        builder: (_, _) => MaterialApp(
          home: Scaffold(
            body: UserSearchBar(
              controller: controller,
              onChanged: (v) => searched = v,
              onFilter: () => filtered = true,
            ),
          ),
        ),
      ),
    );

    await tester.enterText(find.byType(TextField), 'Martin');
    expect(searched, 'Martin');

    await tester.tap(find.byIcon(Icons.filter_list));
    expect(filtered, isTrue);
  });
}
