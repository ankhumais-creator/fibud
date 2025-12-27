// Widget test for Monefy App
import 'package:flutter_test/flutter_test.dart';
import 'package:monefy_app/main.dart';

void main() {
  testWidgets('App loads successfully', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MonefyApp());

    // Verify that app title exists
    expect(find.text('DESEMBER 2025'), findsOneWidget);
  });
}
