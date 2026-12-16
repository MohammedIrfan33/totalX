import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:totalx/views/widgets/location_header.dart';

void main() {
  testWidgets('LocationHeader displays location text and icon', (tester) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(411.43, 911.24),
        builder: (_, _) => const MaterialApp(
          home: Scaffold(
            body: LocationHeader(location: 'Kozhikode, Kerala'),
          ),
        ),
      ),
    );

    expect(find.text('Kozhikode, Kerala'), findsOneWidget);
    expect(find.byIcon(Icons.location_on), findsOneWidget);
  });
}
