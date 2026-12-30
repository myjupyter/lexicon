import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/ui/core/empty_state.dart';
import 'package:lexicon/ui/core/theme.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('centres an extra bold title above its action', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: appTheme(Brightness.light),
        home: Scaffold(
          body: EmptyState(
            title: 'Nothing here',
            message: 'Yet.',
            actions: [
              TextButton(onPressed: () => taps++, child: const Text('Add')),
            ],
          ),
        ),
      ),
    );

    final title = tester.widget<Text>(find.text('Nothing here'));
    await tester.tap(find.text('Add'));

    expect(title.style!.fontWeight, FontWeight.w800);
    expect(
      tester.getCenter(find.byType(Column)),
      tester.getCenter(find.byType(Scaffold)),
    );
    expect(taps, 1);
  });
}
