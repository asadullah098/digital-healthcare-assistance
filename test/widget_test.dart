import 'package:flutter_test/flutter_test.dart';
import 'package:digital_healthcare_assistance/main.dart';

void main() {
  testWidgets('App renders login screen', (WidgetTester tester) async {
    // Verify the app boots and shows the login screen.
    await tester.pumpWidget(const DigitalHealthcareApp());
    await tester.pumpAndSettle();

    // The login screen should display the app name.
    expect(find.text('Welcome Back'), findsOneWidget);
  });
}
