import 'package:material_ui/material_ui.dart';

import 'package:lexicon/domain/models/word_group.dart';
import 'package:lexicon/ui/core/theme.dart';

class ExampleText extends StatelessWidget {
  const ExampleText(
    this.example, {
    super.key,
    this.showsTranslation = true,
    this.isMuted = false,
  });

  final Example example;
  final bool showsTranslation;
  final bool isMuted;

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
            color: isMuted ? theme.colorScheme.onSurfaceVariant : null,
          ),
        ),
        if (example.translation case final translation? when showsTranslation)
          Text(translation, style: theme.translationStyle),
      ],
    );
  }
}
