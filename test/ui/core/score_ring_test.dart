import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/ui/core/score_ring.dart';
import 'package:lexicon/ui/core/theme.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> show(
    WidgetTester tester,
    int score, {
    Brightness brightness = Brightness.light,
    int goal = 8,
    bool isLearned = false,
  }) => tester.pumpWidget(
    MaterialApp(
      theme: appTheme(brightness),
      home: Center(
        child: ScoreRing(score, goal: goal, isLearned: isLearned),
      ),
    ),
  );

  ScoreRingPainter painter(WidgetTester tester) =>
      tester
              .widget<CustomPaint>(
                find.descendant(
                  of: find.byType(ScoreRing),
                  matching: find.byType(CustomPaint),
                ),
              )
              .painter!
          as ScoreRingPainter;

  for (final brightness in Brightness.values) {
    final colors = appTheme(brightness).colorScheme;
    final bands = {
      0: colors.scoreLow,
      3: colors.scoreLow,
      4: colors.scoreMiddle,
      7: colors.scoreMiddle,
      8: colors.scoreHigh,
      9: colors.scoreHigh,
    };

    testWidgets('colours each band in the ${brightness.name} theme', (
      tester,
    ) async {
      for (final MapEntry(key: score, value: color) in bands.entries) {
        await show(tester, score, brightness: brightness);
        await tester.pumpAndSettle();

        expect(find.text('$score'), findsOneWidget);
        expect(painter(tester).color, color);
        expect(painter(tester).fraction, score < 8 ? score / 8 : 1);
      }
    });
  }

  testWidgets('shows a check mark when learned', (tester) async {
    await show(tester, 6, goal: 6, isLearned: true);

    expect(find.byIcon(Icons.check), findsOneWidget);
    expect(find.text('6'), findsNothing);
    expect(find.bySemanticsLabel('Score 6 of 10, learned'), findsOneWidget);
  });

  testWidgets('keeps the number at the goal until learned', (tester) async {
    await show(tester, 8);

    expect(find.byIcon(Icons.check), findsNothing);
    expect(find.text('8'), findsOneWidget);
    expect(painter(tester).fraction, 1);
  });
}
