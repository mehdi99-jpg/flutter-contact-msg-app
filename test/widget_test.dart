import 'package:flutter_test/flutter_test.dart';
import 'package:contacts_msg_app/main.dart';

void main() {
  testWidgets('Login view smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const ContactsMsgApp());

    // Verify that the login screen title or contents are displayed.
    expect(find.text('Basic Authentication'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
  });
}
