import 'package:material_ui/material_ui.dart';

const flatCardRadius = BorderRadius.all(Radius.circular(16));

class FlatCard extends StatelessWidget {
  const FlatCard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      shape: const RoundedRectangleBorder(borderRadius: flatCardRadius),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}
