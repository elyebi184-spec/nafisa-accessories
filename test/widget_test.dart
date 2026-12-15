import 'package:flutter_test/flutter_test.dart';
import 'package:nafisa_accessories/main.dart';

void main() {
  testWidgets('Nafisa app loads', (WidgetTester tester) async {
    await tester.pumpWidget(const NafisaApp());

    expect(find.text('NAFISA'), findsOneWidget);
  });
}