import 'dart:math';

import 'package:material_ui/material_ui.dart';

class AdaptiveGrid extends StatelessWidget {
  const AdaptiveGrid({super.key, required this.children});

  static const _minColumnWidth = 320.0;
  static const _spacing = 8.0;

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = max(
          1,
          (constraints.maxWidth + _spacing) ~/ (_minColumnWidth + _spacing),
        );
        final width =
            (constraints.maxWidth - _spacing * (columns - 1)) / columns;
        return Wrap(
          spacing: _spacing,
          runSpacing: _spacing,
          children: [
            for (final child in children) SizedBox(width: width, child: child),
          ],
        );
      },
    );
  }
}
