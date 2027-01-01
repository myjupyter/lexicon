import 'package:material_ui/material_ui.dart';

import 'package:lexicon/ui/core/theme.dart';

class LearnButton extends StatelessWidget {
  const LearnButton({
    super.key,
    required this.isLearning,
    required this.onPressed,
  });

  final bool isLearning;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = ButtonStyle(
      shape: const WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: controlRadius),
      ),
      textStyle: WidgetStatePropertyAll(theme.buttonLabelStyle),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 16),
      ),
      minimumSize: const WidgetStatePropertyAll(Size(64, 32)),
    );
    return isLearning
        ? FilledButton.icon(
            style: style,
            onPressed: onPressed,
            icon: const Icon(Icons.check, size: 18),
            label: const Text('Learning'),
          )
        : OutlinedButton.icon(
            style: style.copyWith(
              side: WidgetStatePropertyAll(
                BorderSide(color: theme.colorScheme.outline),
              ),
            ),
            onPressed: onPressed,
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Learn'),
          );
  }
}
