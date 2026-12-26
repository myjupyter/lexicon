import 'package:material_ui/material_ui.dart';

import '../../../domain/models/word_group.dart';

class SenseCard extends StatelessWidget {
  const SenseCard({
    super.key,
    required this.sense,
    required this.isExpanded,
    required this.onToggle,
  });

  final WordSense sense;
  final bool isExpanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasTranslations = sense.translations.isNotEmpty;
    final meaning = Text(sense.meaning, style: theme.textTheme.bodyLarge);
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Semantics(
        expanded: isExpanded,
        child: InkWell(
          onTap: onToggle,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 12,
                  children: [
                    Expanded(
                      child: hasTranslations
                          ? Text(
                              sense.translations.join(', '),
                              style: theme.textTheme.titleMedium,
                            )
                          : meaning,
                    ),
                    Icon(
                      isExpanded ? Icons.expand_less : Icons.expand_more,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ],
                ),
                if (sense.examples.firstOrNull case final example?)
                  _ExampleText(example, showsTranslation: isExpanded),
                if (isExpanded) ...[
                  if (hasTranslations) meaning,
                  if (sense.grammar.isNotEmpty) _GrammarNotes(sense.grammar),
                  for (final example in sense.examples.skip(1))
                    _ExampleText(example, showsTranslation: true),
                ],
              ],
            ),
          ),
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
  const _ExampleText(this.example, {required this.showsTranslation});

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
