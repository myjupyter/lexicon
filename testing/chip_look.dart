import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/ui/core/theme.dart';
import 'package:material_ui/material_ui.dart';

void expectSharedChipLook(
  WidgetTester tester,
  String label, {
  Type? within,
  required bool selected,
}) {
  final text = within == null
      ? find.text(label)
      : find.descendant(of: find.byType(within), matching: find.text(label));
  final ink = find.ancestor(of: text, matching: find.byType(Ink)).first;
  final decoration = tester.widget<Ink>(ink).decoration! as ShapeDecoration;
  final shape = decoration.shape as RoundedRectangleBorder;
  final colors = Theme.of(tester.element(text)).colorScheme;
  final style = tester
      .widget<RichText>(
        find.descendant(of: text, matching: find.byType(RichText)),
      )
      .text
      .style!;

  expect(shape.borderRadius, controlRadius, reason: label);
  expect(shape.side.color, selected ? colors.primary : colors.outline);
  expect(decoration.color, selected ? colors.primary : Colors.transparent);
  expect(style.color, selected ? colors.onPrimary : colors.onSurface);
  expect(style.fontWeight, FontWeight.w800, reason: label);
}
