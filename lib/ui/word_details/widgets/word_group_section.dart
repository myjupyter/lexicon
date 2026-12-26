import 'package:material_ui/material_ui.dart';

import '../../../domain/models/part_of_speech.dart';
import '../../../domain/models/word_group.dart';
import 'sense_card.dart';

class WordGroupSection extends StatelessWidget {
  const WordGroupSection({super.key, required this.group, this.stateText});

  final WordGroup group;
  final String? stateText;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Row(
          spacing: 12,
          children: [
            Chip(label: Text(_labelFor(group.partOfSpeech))),
            Flexible(
              child: Text(
                group.transcription,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
        for (final sense in group.senses ?? const <WordSense>[])
          SenseCard(sense: sense),
        if (stateText case final stateText?)
          Text(
            stateText,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }

  String _labelFor(PartOfSpeech partOfSpeech) => switch (partOfSpeech) {
    PartOfSpeech.noun => 'Noun',
    PartOfSpeech.verb => 'Verb',
    PartOfSpeech.adjective => 'Adjective',
    PartOfSpeech.adverb => 'Adverb',
    PartOfSpeech.pronoun => 'Pronoun',
    PartOfSpeech.preposition => 'Preposition',
    PartOfSpeech.conjunction => 'Conjunction',
    PartOfSpeech.interjection => 'Interjection',
    PartOfSpeech.determiner => 'Determiner',
    PartOfSpeech.phrasalVerb => 'Phrasal verb',
    PartOfSpeech.idiom => 'Idiom',
    PartOfSpeech.phrase => 'Phrase',
  };
}
