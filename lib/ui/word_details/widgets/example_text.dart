import 'package:material_ui/material_ui.dart';

import '../../../domain/models/word_group.dart';

class ExampleText extends StatelessWidget {
  const ExampleText(this.example, {super.key, this.showsTranslation = true});

  final Example example;
  final bool showsTranslation;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          example.sentence,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontStyle: FontStyle.italic,
          ),
        ),
        if (example.translation case final translation? when showsTranslation)
          Text(
            translation,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.secondary,
            ),
          ),
      ],
    );
  }
}
