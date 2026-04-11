import 'package:flutter_test/flutter_test.dart';

import 'package:mini_contact_app/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const ContactsApp());
    
    // Wait for SplashScreen duration (2500ms + transition)
    await tester.pumpAndSettle(const Duration(seconds: 4));
    
    // The app should render the HomeScreen with "Contacts" title.
    expect(find.text('Contacts'), findsOneWidget);
  });
}
