import 'package:material_ui/material_ui.dart';

import '../../../domain/models/word_group.dart';

class SenseCard extends StatelessWidget {
  const SenseCard({super.key, required this.sense});

  final WordSense sense;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            if (sense.translations.isNotEmpty)
              Text(
                sense.translations.join(', '),
                style: theme.textTheme.titleMedium,
              ),
            Text(sense.meaning, style: theme.textTheme.bodyLarge),
            if (sense.grammar.isNotEmpty) _GrammarNotes(sense.grammar),
            for (final example in sense.examples) _ExampleText(example),
          ],
        ),
      ),
    );
  }
}

class _GrammarNotes extends StatelessWidget {
  const _GrammarNotes(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Grammar', style: theme.textTheme.labelMedium),
        Text(text, style: theme.textTheme.bodyMedium),
      ],
    );
  }
}

class _ExampleText extends StatelessWidget {
  const _ExampleText(this.example);

  final Example example;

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
        if (example.translation case final translation?)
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
