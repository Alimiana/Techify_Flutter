import 'package:flutter_test/flutter_test.dart';
import 'package:techfiy_app/main.dart';

void main() {
  testWidgets('TECHFIY login screen loads', (WidgetTester tester) async {
    await tester.pumpWidget(const TechfiyApp());
    expect(find.text('TECHFIY'), findsOneWidget);
  });
}