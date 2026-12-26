import 'package:flutter/foundation.dart';

import '../../../models/language.dart';
import '../../../models/part_of_speech.dart';
import '../../../models/source_context.dart';
import '../../../models/word.dart';
import '../../../models/word_group.dart';

const hiddenWord = '…';

@immutable
class CardQuestion {
  const CardQuestion({
    required this.wordId,
    required this.language,
    required this.partOfSpeech,
    required this.prompt,
    required this.answer,
    required this.transcription,
  });

  final String wordId;
  final Language language;
  final PartOfSpeech partOfSpeech;
  final String prompt;
  final String answer;
  final String transcription;

  Object get _fields =>
      (wordId, language, partOfSpeech, prompt, answer, transcription);

  @override
  bool operator ==(Object other) =>
      other is CardQuestion && other._fields == _fields;

  @override
  int get hashCode => _fields.hashCode;
}

CardQuestion? cardQuestion(Word word, List<ContextLink> links) {
  final chosen = _markedSense(word, links) ?? _firstSense(word);
  if (chosen == null) return null;
  final (group, sense) = chosen;
  final clue = sense.translations.isEmpty
      ? sense.meaning
      : sense.translations.join(', ');
  return CardQuestion(
    wordId: word.id,
    language: word.studiedLanguage,
    partOfSpeech: group.partOfSpeech,
    prompt: _hide(clue, [
      word.headword,
      word.enteredWord,
      ...?group.details?.forms.values.map((form) => form.text),
    ]),
    answer: word.headword,
    transcription: group.transcription,
  );
}

(WordGroup, WordSense)? _markedSense(Word word, List<ContextLink> links) {
  for (final ContextLink(:groupIndex, :senseIndex) in links) {
    if (groupIndex == null || senseIndex == null) continue;
    if (groupIndex >= word.groups.length) continue;
    final group = word.groups[groupIndex];
    final senses = group.senses ?? const [];
    if (senseIndex < senses.length) return (group, senses[senseIndex]);
  }
  return null;
}

(WordGroup, WordSense)? _firstSense(Word word) {
  for (final group in word.groups) {
    if (group.senses case [final first, ...]) return (group, first);
  }
  return null;
}

String _hide(String text, List<String> forms) {
  final alternatives =
      forms.where((form) => form.trim().isNotEmpty).toSet().toList()
        ..sort((a, b) => b.length.compareTo(a.length));
  final pattern = alternatives
      .map((form) => RegExp.escape(form).replaceAll(RegExp("['’]"), "['’]"))
      .join('|');
  return text.replaceAll(
    RegExp(
      '(?<![\\p{L}\\p{M}])(?:$pattern)(?![\\p{L}\\p{M}])',
      caseSensitive: false,
      unicode: true,
    ),
    hiddenWord,
  );
}
