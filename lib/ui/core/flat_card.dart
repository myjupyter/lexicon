import 'package:material_ui/material_ui.dart';

import 'theme.dart';

class FlatCard extends StatelessWidget {
  const FlatCard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      shape: const RoundedRectangleBorder(borderRadius: cardRadius),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}
