import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/ui/core/window_width.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  for (final (width, isWide) in [(599.0, false), (600.0, true)]) {
    testWidgets('a window $width wide is wide: $isWide', (tester) async {
      tester.view.physicalSize = Size(width, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      late bool answer;

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              answer = isWideWindow(context);
              return const SizedBox();
            },
          ),
        ),
      );

      expect(answer, isWide);
    });
  }
}
