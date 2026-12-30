import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/ui/core/page_app_bar.dart';
import 'package:lexicon/ui/core/theme.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('centres an extra bold title beside a chevron', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: appTheme(Brightness.light),
        home: const SizedBox.shrink(),
      ),
    );
    tester
        .state<NavigatorState>(find.byType(Navigator))
        .push(
          MaterialPageRoute<void>(
            builder: (_) =>
                const Scaffold(appBar: PageAppBar(title: 'Settings')),
          ),
        );
    await tester.pumpAndSettle();

    final title = find.text('Settings');
    final style = DefaultTextStyle.of(tester.element(title)).style;
    final bar = tester.getRect(find.byType(AppBar));

    expect(tester.getCenter(title).dx, bar.center.dx);
    expect(bar.height, pageToolbarHeight);
    expect(style.fontSize, 20);
    expect(style.fontWeight, FontWeight.w800);
    expect(find.byIcon(Icons.arrow_back_ios_new), findsOneWidget);
  });
}
