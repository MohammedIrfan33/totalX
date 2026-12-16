import 'package:flutter_test/flutter_test.dart';
import 'package:totalx/main.dart';
import 'package:totalx/views/screens/welcome_screen.dart';

void main() {
  testWidgets('MyApp launches WelcomeScreen', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.byType(WelcomeScreen), findsOneWidget);
  });
}
