import 'package:flutter_test/flutter_test.dart';
import 'package:grab_flutter/main.dart';

void main() {
  testWidgets('Grab home screen displays its main sections', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const GrabDemoApp());
    await tester.pumpAndSettle();

    expect(find.text('Search the Grab app'), findsOneWidget);
    expect(find.text('Transport'), findsOneWidget);
    expect(find.text('Order Now'), findsOneWidget);
  });
}
