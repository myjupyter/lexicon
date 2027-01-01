import 'package:material_ui/material_ui.dart';

import 'package:lexicon/domain/models/practice.dart';

class NumberChoices extends StatelessWidget {
  const NumberChoices({
    super.key,
    required this.values,
    required this.selected,
    required this.label,
    required this.onSelected,
  });

  final List<int> values;
  final int selected;
  final String Function(int value) label;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final value in values)
            ChoiceChip(
              label: Text(label(value)),
              selected: value == selected,
              onSelected: (_) => onSelected(value),
            ),
        ],
      ),
    );
  }
}

String exerciseName(ExerciseType exercise) => switch (exercise) {
  ExerciseType.cards => 'Cards',
  ExerciseType.gaps => 'Fill the gaps',
};
