import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:totalx/data/models/user_model.dart';
import 'package:totalx/views/widgets/sort_sheet.dart';

void main() {
  testWidgets('SortSheet displays options and returns selected AgeFilter',
      (tester) async {
    AgeFilter? selected;

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(411.43, 911.24),
        builder: (_, _) => MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () async {
                  selected = await showSortSheet(context, AgeFilter.all);
                },
                child: const Text('Sort'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Sort'));
    await tester.pumpAndSettle();

    expect(find.text('All'), findsOneWidget);
    expect(find.text('Age: Elder (60+)'), findsOneWidget);
    expect(find.text('Age: Younger (< 60)'), findsOneWidget);

    await tester.tap(find.text('Age: Elder (60+)'));
    await tester.pumpAndSettle();

    expect(selected, AgeFilter.elder);
  });
}
