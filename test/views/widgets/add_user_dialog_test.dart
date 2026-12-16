import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:totalx/data/models/user_model.dart';
import 'package:totalx/views/widgets/add_user_dialog.dart';

void main() {
  testWidgets('AddUserDialog validates inputs, picks photo, and pops AppUser',
      (tester) async {
    AppUser? result;
    var photoPicked = false;

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(411.43, 911.24),
        builder: (_, _) => MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () async {
                  result = await showDialog<AppUser>(
                    context: context,
                    builder: (_) => AddUserDialog(
                      onPickPhoto: () async {
                        photoPicked = true;
                        return null;
                      },
                    ),
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.text('Add A New User'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.photo_camera_outlined));
    await tester.pump();
    expect(photoPicked, isTrue);

    await tester.ensureVisible(find.text('Save'));
    await tester.tap(find.text('Save'));
    await tester.pump();
    expect(find.text('Enter a name'), findsOneWidget);
    expect(find.text('Enter a valid age'), findsOneWidget);
    expect(find.text('Enter a valid mobile number'), findsOneWidget);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Zara Ali');
    await tester.enterText(fields.at(1), '26');
    await tester.enterText(fields.at(2), '9876543210');
    await tester.ensureVisible(find.text('Save'));
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(result, isNotNull);
    expect(result!.name, 'Zara Ali');
    expect(result!.age, 26);
    expect(result!.phone, '9876543210');
  });
}
