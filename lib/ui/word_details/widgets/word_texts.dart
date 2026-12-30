import 'package:material_ui/material_ui.dart';

import 'package:lexicon/domain/models/source_context.dart';
import 'package:lexicon/ui/core/flat_card.dart';
import 'package:lexicon/ui/core/theme.dart';
import 'package:lexicon/ui/word_details/widgets/highlighted_text.dart';

class WordTexts extends StatelessWidget {
  const WordTexts({super.key, required this.texts});

  final List<WordContext> texts;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text('From your texts', style: Theme.of(context).sectionStyle),
        ),
        for (final saved in texts)
          _TextCard(saved, key: ValueKey(saved.link.id)),
      ],
    );
  }
}

class _TextCard extends StatelessWidget {
  const _TextCard(this.saved, {super.key});

  final WordContext saved;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return FlatCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            HighlightedText(
              saved.context.text,
              spans: saved.link.spans,
              style: theme.textTheme.bodyLarge,
            ),
            if (saved.context.translation case final translation?)
              Text(translation, style: theme.translationStyle),
          ],
        ),
      ),
    );
  }
}
