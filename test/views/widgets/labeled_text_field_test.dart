import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:totalx/core/utils/validators.dart';
import 'package:totalx/views/widgets/labeled_text_field.dart';

void main() {
  testWidgets('LabeledTextField displays label and validates input',
      (tester) async {
    final formKey = GlobalKey<FormState>();
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(411.43, 911.24),
        builder: (_, _) => MaterialApp(
          home: Scaffold(
            body: Form(
              key: formKey,
              child: LabeledTextField(
                label: 'Name',
                controller: controller,
                validator: Validators.validateName,
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Name'), findsOneWidget);
    expect(formKey.currentState!.validate(), isFalse);
    await tester.pump();
    expect(find.text('Enter a name'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), 'Aarav');
    expect(formKey.currentState!.validate(), isTrue);
  });
}
