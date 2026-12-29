import 'package:material_ui/material_ui.dart';

class ViewSwitch extends StatelessWidget {
  const ViewSwitch({
    super.key,
    required this.meaningsLabel,
    required this.showsDetails,
    required this.onChanged,
  });

  final String meaningsLabel;
  final bool showsDetails;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: Theme.of(context).colorScheme.secondaryContainer,
        shape: const StadiumBorder(),
      ),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Row(
          children: [
            Expanded(
              child: _Segment(
                label: meaningsLabel,
                isSelected: !showsDetails,
                onPressed: () => onChanged(false),
              ),
            ),
            Expanded(
              child: _Segment(
                label: 'Details',
                isSelected: showsDetails,
                onPressed: () => onChanged(true),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.isSelected,
    required this.onPressed,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Semantics(
      selected: isSelected,
      inMutuallyExclusiveGroup: true,
      child: TextButton(
        style: TextButton.styleFrom(
          backgroundColor: isSelected ? colors.primary : Colors.transparent,
          foregroundColor: isSelected ? colors.onPrimary : colors.onSurface,
          textStyle: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
          minimumSize: const Size.fromHeight(40),
        ),
        onPressed: onPressed,
        child: Text(label),
      ),
    );
  }
}
