import 'package:flutter/foundation.dart';

import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/part_of_speech.dart';
import 'package:lexicon/domain/models/source_context.dart';
import 'package:lexicon/domain/models/word.dart';
import 'package:lexicon/domain/use_cases/practice/sense_selection.dart';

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
  final used = usedSense(word, links);
  if (used == null) return null;
  return CardQuestion(
    wordId: word.id,
    language: word.studiedLanguage,
    partOfSpeech: used.group.partOfSpeech,
    prompt: senseClue(word, used),
    answer: word.headword,
    transcription: used.group.transcription,
  );
}
