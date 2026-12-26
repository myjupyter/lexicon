import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/ui/core/adaptive_grid.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<List<Rect>> layOut(WidgetTester tester, double width) async {
    tester.view.physicalSize = Size(width, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AdaptiveGrid(
            children: [
              for (var i = 0; i < 3; i++)
                SizedBox(key: ValueKey(i), height: 100),
            ],
          ),
        ),
      ),
    );
    return [
      for (var i = 0; i < 3; i++) tester.getRect(find.byKey(ValueKey(i))),
    ];
  }

  testWidgets('is a vertical list on a phone', (tester) async {
    final items = await layOut(tester, 390);

    expect({for (final item in items) item.width}, {390.0});
    expect({for (final item in items) item.top}, hasLength(3));
  });

  testWidgets('puts items side by side on a wide screen', (tester) async {
    final items = await layOut(tester, 1000);

    expect({for (final item in items) item.top}, {0.0});
    expect(items.first.width, closeTo(328, 0.1));
  });
}
