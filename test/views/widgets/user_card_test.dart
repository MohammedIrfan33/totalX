import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:totalx/data/models/user_model.dart';
import 'package:totalx/views/widgets/user_card.dart';

void main() {
  testWidgets('UserCard displays user name, age, and fallback initial',
      (tester) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(411.43, 911.24),
        builder: (_, _) => const MaterialApp(
          home: Scaffold(
            body: UserCard(
              user: AppUser(
                id: '1',
                name: 'Martin Dokidis',
                age: 34,
                phone: '9876543210',
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Martin Dokidis'), findsOneWidget);
    expect(find.text('Age: 34'), findsOneWidget);
    expect(find.text('9876543210'), findsOneWidget);
    expect(find.text('M'), findsOneWidget);
  });
}
