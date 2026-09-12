import 'package:flutter_test/flutter_test.dart';
import 'package:mentor_lync/main.dart';

void main() {
  testWidgets('MentorLyncApp mounts and renders splash branding',
      (WidgetTester tester) async {
    // Build our app and trigger an initial frame.
    await tester.pumpWidget(const MentorLyncApp());

    // Verify splash brand texts are rendered.
    expect(find.text('MentorLync'), findsOneWidget);
    expect(
      find.text('Executive Mentorship & Real-Time Advisory'),
      findsOneWidget,
    );
  });
}
