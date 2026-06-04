import 'package:flutter_test/flutter_test.dart';
import 'package:pronunciation_game/main.dart';

void main() {
  testWidgets('Home screen smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const PronunciationGameApp());

    // Verify that we are on the Home Screen.
    expect(find.text('SpeakUp!'), findsOneWidget);
    expect(find.text('PLAY'), findsOneWidget);
  });
}
