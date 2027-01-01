import 'package:material_ui/material_ui.dart';

import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/word_group.dart';
import 'package:lexicon/ui/core/flat_card.dart';
import 'package:lexicon/ui/core/learn_button.dart';
import 'package:lexicon/ui/core/learning_ring.dart';
import 'package:lexicon/ui/core/theme.dart';
import 'package:lexicon/ui/word_details/widgets/example_text.dart';

class SenseCard extends StatelessWidget {
  const SenseCard({
    super.key,
    required this.language,
    required this.sense,
    required this.isExpanded,
    required this.onToggle,
    required this.onToggleLearning,
    this.isMet = false,
  });

  final Language language;
  final WordSense sense;
  final bool isExpanded;
  final VoidCallback onToggle;
  final bool isMet;
  final VoidCallback onToggleLearning;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasTranslations = sense.translations.isNotEmpty;
    final meaning = Text(sense.meaning, style: theme.textTheme.bodyLarge);
    return FlatCard(
      isOutlined: sense.isLearning,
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
                if (isMet) const _MetInText(),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 12,
                  children: [
                    Expanded(
                      child: hasTranslations
                          ? Text(
                              sense.translations.join(', '),
                              style: theme.itemTitleStyle,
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
                  ExampleText(
                    example,
                    showsTranslation: isExpanded,
                    isMuted: !isExpanded,
                  ),
                if (isExpanded) ...[
                  if (hasTranslations) meaning,
                  if (sense.grammar.isNotEmpty) _GrammarNotes(sense.grammar),
                  for (final example in sense.examples.skip(1))
                    ExampleText(example),
                ],
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    LearnButton(
                      isLearning: sense.isLearning,
                      onPressed: onToggleLearning,
                    ),
                    if (sense.isLearning)
                      LearningRing(
                        sense.progress?.score ?? 0,
                        language: language,
                        isLearned: sense.progress?.isLearned ?? false,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MetInText extends StatelessWidget {
  const _MetInText();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.accentText;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        Icon(Icons.bookmark, size: 16, color: color),
        Flexible(child: Text('Met in your text', style: theme.captionStyle)),
      ],
    );
  }
}

class _GrammarNotes extends StatelessWidget {
  const _GrammarNotes(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.secondaryContainer,
        borderRadius: fieldRadius,
      ),
      child: SizedBox(
        width: double.infinity,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Grammar', style: theme.captionStyle),
              Text(text, style: theme.textTheme.bodyMedium),
            ],
          ),
        ),
      ),
    );
  }
}
