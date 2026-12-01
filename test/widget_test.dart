
import 'package:flutter_test/flutter_test.dart';
import 'package:myapp/main.dart';

void main() {
  testWidgets('Number Guessing Game test', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Number Guessing Game'), findsOneWidget);
  });
}
