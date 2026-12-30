import 'package:material_ui/material_ui.dart';

import 'package:lexicon/ui/core/theme.dart';

class FlatCard extends StatelessWidget {
  const FlatCard({super.key, required this.child, this.color});

  final Widget child;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: color ?? Theme.of(context).colorScheme.surfaceContainerLow,
      shape: const RoundedRectangleBorder(borderRadius: cardRadius),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}
