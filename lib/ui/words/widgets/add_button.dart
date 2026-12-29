import 'package:material_ui/material_ui.dart';

class AddButton extends StatefulWidget {
  const AddButton({super.key, required this.onAdd, required this.onFromText});

  final VoidCallback onAdd;
  final VoidCallback onFromText;

  @override
  State<AddButton> createState() => _AddButtonState();
}

class _AddButtonState extends State<AddButton> {
  final _overlay = OverlayPortalController();
  final _anchor = LayerLink();
  final _targetKey = GlobalKey();
  bool _isOverTarget = false;

  bool _isOnTarget(Offset position) {
    final box = _targetKey.currentContext?.findRenderObject() as RenderBox?;
    return box != null && box.size.contains(box.globalToLocal(position));
  }

  void _track(Offset position) {
    final isOverTarget = _isOnTarget(position);
    if (isOverTarget != _isOverTarget) {
      setState(() => _isOverTarget = isOverTarget);
    }
  }

  void _release(Offset position) {
    final isChosen = _isOnTarget(position);
    _close();
    if (isChosen) widget.onFromText();
  }

  void _close() {
    _overlay.hide();
    setState(() => _isOverTarget = false);
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _anchor,
      child: OverlayPortal(
        controller: _overlay,
        overlayChildBuilder: (context) => Positioned(
          left: 0,
          top: 0,
          child: CompositedTransformFollower(
            link: _anchor,
            targetAnchor: Alignment.topRight,
            followerAnchor: Alignment.bottomRight,
            offset: const Offset(0, -16),
            child: _FromTextTarget(
              key: _targetKey,
              isHighlighted: _isOverTarget,
            ),
          ),
        ),
        child: GestureDetector(
          onLongPressStart: (_) => _overlay.show(),
          onLongPressMoveUpdate: (details) => _track(details.globalPosition),
          onLongPressEnd: (details) => _release(details.globalPosition),
          onLongPressCancel: _close,
          child: FloatingActionButton(
            shape: const CircleBorder(),
            onPressed: widget.onAdd,
            child: const Icon(Icons.add, semanticLabel: 'Add word'),
          ),
        ),
      ),
    );
  }
}

class _FromTextTarget extends StatelessWidget {
  const _FromTextTarget({super.key, required this.isHighlighted});

  final bool isHighlighted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final foreground = isHighlighted
        ? colors.onPrimary
        : colors.onSecondaryContainer;
    return Material(
      elevation: 3,
      shape: const StadiumBorder(),
      color: isHighlighted ? colors.primary : colors.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [
            Icon(Icons.notes, color: foreground),
            Text(
              'From text',
              style: theme.textTheme.labelLarge?.copyWith(color: foreground),
            ),
          ],
        ),
      ),
    );
  }
}
