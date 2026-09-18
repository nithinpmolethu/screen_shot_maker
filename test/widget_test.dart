import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:screen_shot_maker/main.dart';

void main() {
  testWidgets('App loads smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      const ProviderScope(
        child: ScreenshotMakerApp(),
      ),
    );

    // Verify that the Home screen is shown.
    expect(find.text('Screenshot Maker'), findsAtLeast(1));
  });
}
