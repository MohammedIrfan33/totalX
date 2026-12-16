import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:totalx/views/widgets/icon_tile.dart';

void main() {
  testWidgets('IconTile renders image inside decorated box', (tester) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(411.43, 911.24),
        builder: (_, _) => const MaterialApp(
          home: Scaffold(
            body: IconTile(
              image: AssetImage('assets/images/Mobile phone.png'),
            ),
          ),
        ),
      ),
    );

    expect(find.byType(IconTile), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
  });
}
