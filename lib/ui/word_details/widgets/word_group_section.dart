import 'package:material_ui/material_ui.dart';

import '../../../domain/models/word_group.dart';
import 'sense_card.dart';

class WordGroupSection extends StatelessWidget {
  const WordGroupSection({
    super.key,
    required this.group,
    required this.isToggled,
    required this.onToggle,
    this.label,
    this.stateText,
  });

  final WordGroup group;
  final bool Function(int senseIndex) isToggled;
  final ValueChanged<int> onToggle;
  final String? label;
  final String? stateText;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final secondaryColor = theme.colorScheme.onSurfaceVariant;
    final senses = group.senses ?? const <WordSense>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Row(
          spacing: 12,
          children: [
            if (label case final label?)
              Text(label, style: theme.textTheme.titleMedium),
            Flexible(
              child: Text(
                group.transcription,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: secondaryColor,
                ),
              ),
            ),
          ],
        ),
        for (final (index, sense) in senses.indexed)
          SenseCard(
            sense: sense,
            isExpanded: (senses.length == 1) != isToggled(index),
            onToggle: () => onToggle(index),
          ),
        if (stateText case final stateText?)
          Text(
            stateText,
            style: theme.textTheme.bodyMedium?.copyWith(color: secondaryColor),
          ),
      ],
    );
  }
}
