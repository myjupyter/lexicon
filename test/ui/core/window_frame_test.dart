import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/ui/core/adaptive_modal.dart';
import 'package:lexicon/ui/core/window_frame.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/window.dart';

void main() {
  const narrow = Size(400, 800);
  const wide = Size(1200, 800);

  Future<void> open(
    WidgetTester tester,
    Size size, {
    double lines = 1,
    bool canPop = true,
  }) async {
    setWindowSize(tester, size);
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => showAdaptiveModal<void>(
              context,
              builder: (context) => PopScope(
                canPop: canPop,
                child: WindowFrame(
                  title: 'Title',
                  body: SizedBox(height: lines * 100),
                  bottom: const Text('Bottom'),
                ),
              ),
            ),
            child: const Text('Open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
  }

  testWidgets('is a bottom sheet without a close button when narrow', (
    tester,
  ) async {
    await open(tester, narrow);

    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.byType(Dialog), findsNothing);
    expect(find.byTooltip('Close'), findsNothing);
  });

  testWidgets('is a 560px dialog as tall as its content when wide', (
    tester,
  ) async {
    await open(tester, wide);

    final size = tester.getSize(find.byType(WindowFrame));
    expect(size.width, 560);
    expect(size.height, lessThan(300));
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.byType(WindowFrame), findsNothing);
  });

  for (final size in [narrow, wide]) {
    testWidgets('scrolls long content between fixed parts at $size', (
      tester,
    ) async {
      await open(tester, size, lines: 30);
      final title = tester.getTopLeft(find.text('Title'));
      final bottom = tester.getTopLeft(find.text('Bottom'));

      await tester.drag(
        find.byType(SingleChildScrollView).last,
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();

      expect(tester.getTopLeft(find.text('Title')), title);
      expect(tester.getTopLeft(find.text('Bottom')), bottom);
      expect(bottom.dy, lessThan(size.height));
    });

    testWidgets('closes by a tap outside that back cannot at $size', (
      tester,
    ) async {
      await open(tester, size, canPop: false);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(WindowFrame), findsOneWidget);

      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      expect(find.byType(WindowFrame), findsNothing);
    });
  }

  testWidgets('keeps the bottom above the keyboard', (tester) async {
    await open(tester, narrow);

    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pumpAndSettle();

    expect(tester.getBottomLeft(find.text('Bottom')).dy, lessThan(500));
  });

  testWidgets('scrolls as a whole when the keyboard leaves no room', (
    tester,
  ) async {
    await open(tester, const Size(667, 375));
    tester.view.viewInsets = const FakeViewPadding(bottom: 200);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.ensureVisible(find.text('Bottom'));
    await tester.pumpAndSettle();

    expect(tester.getBottomLeft(find.text('Bottom')).dy, lessThan(175));
  });

  testWidgets('a sheet closes by a swipe down', (tester) async {
    await open(tester, narrow);

    await tester.fling(find.text('Title'), const Offset(0, 300), 1000);
    await tester.pumpAndSettle();

    expect(find.byType(WindowFrame), findsNothing);
  });
}
