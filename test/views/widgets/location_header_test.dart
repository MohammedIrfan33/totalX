import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:totalx/views/widgets/location_header.dart';

void main() {
  testWidgets('LocationHeader displays location, icon, and logout callback',
      (tester) async {
    var loggedOut = false;

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(411.43, 911.24),
        builder: (_, _) => MaterialApp(
          home: Scaffold(
            body: LocationHeader(
              location: 'Kozhikode, Kerala',
              onLogout: () => loggedOut = true,
            ),
          ),
        ),
      ),
    );

    expect(find.text('Kozhikode, Kerala'), findsOneWidget);
    expect(find.byIcon(Icons.location_on), findsOneWidget);
    expect(find.byIcon(Icons.logout_rounded), findsOneWidget);

    await tester.tap(find.byIcon(Icons.logout_rounded));
    expect(loggedOut, isTrue);
  });
}
