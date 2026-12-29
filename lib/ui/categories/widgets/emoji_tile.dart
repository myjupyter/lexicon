import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';

class EmojiTile extends StatelessWidget {
  const EmojiTile({
    super.key,
    required this.child,
    required this.onTap,
    this.isSelected = false,
  });

  EmojiTile.glyph(
    String glyph, {
    super.key,
    required this.onTap,
    this.isSelected = false,
  }) : child = Text(glyph, style: const TextStyle(fontSize: 22));

  static const size = 44.0;
  static const _radius = 12.0;

  final Widget child;
  final VoidCallback onTap;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: isSelected,
      child: SizedBox.square(
        dimension: size,
        child: Material(
          color: isSelected ? colors.surfaceContainerHigh : Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_radius),
            side: isSelected
                ? BorderSide(color: colors.accentText, width: 2)
                : BorderSide(color: colors.outline),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Center(child: child),
          ),
        ),
      ),
    );
  }
}
