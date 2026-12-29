import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/ui/words/widgets/add_button.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late int added;
  late int fromText;

  Future<void> pump(WidgetTester tester) async {
    added = 0;
    fromText = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          floatingActionButton: AddButton(
            onAdd: () => added++,
            onFromText: () => fromText++,
          ),
        ),
      ),
    );
  }

  Future<TestGesture> longPress(WidgetTester tester) async {
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(FloatingActionButton)),
    );
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 100));
    await tester.pump();
    return gesture;
  }

  testWidgets('is a circle in the bottom right corner', (tester) async {
    await pump(tester);

    final button = find.byType(FloatingActionButton);
    final screen = tester.getSize(find.byType(Scaffold));

    expect(
      tester.widget<FloatingActionButton>(button).shape,
      const CircleBorder(),
    );
    expect(tester.getSize(button).width, tester.getSize(button).height);
    expect(
      tester.getBottomRight(button),
      Offset(screen.width - 16, screen.height - 16),
    );
  });

  testWidgets('a tap adds a word and shows no target', (tester) async {
    await pump(tester);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    expect((added, fromText), (1, 0));
    expect(find.text('From text'), findsNothing);
  });

  testWidgets('releasing on the target opens the text', (tester) async {
    await pump(tester);
    final gesture = await longPress(tester);

    await gesture.moveTo(tester.getCenter(find.text('From text')));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();

    expect((added, fromText), (0, 1));
    expect(find.text('From text'), findsNothing);
  });

  testWidgets('releasing elsewhere does nothing', (tester) async {
    await pump(tester);
    final gesture = await longPress(tester);
    expect(find.text('From text'), findsOneWidget);

    await gesture.moveTo(const Offset(20, 20));
    await gesture.up();
    await tester.pumpAndSettle();

    expect((added, fromText), (0, 0));
    expect(find.text('From text'), findsNothing);
  });
}
