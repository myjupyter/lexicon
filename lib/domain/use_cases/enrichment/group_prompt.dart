import '../../models/json_schema.dart';
import '../../models/language.dart';
import '../../models/word_group.dart';

class GroupPrompt {
  const GroupPrompt({required this.studied, required this.native});

  static const maxSenses = 6;

  final Language studied;
  final Language native;

  bool get withTranslations => studied != native;

  String get _studied => studied.englishName;

  String get _native => native.englishName;

  String userMessage(String lemma, WordGroup group) => [
    'Word: $lemma',
    'Part of speech: ${group.partOfSpeech.code}',
    'Transcription: ${group.transcription}',
    if (group.gender case final gender?) 'Gender: ${gender.code}',
    if (group.hint case final hint?) 'Which word: $hint',
  ].join('\n');

  String get systemInstruction => [
    _senseRules,
    withTranslations ? _translationRules : _noTranslationRules,
    '\nBe concise and accurate. Never invent meanings.',
  ].join('\n');

  String get _senseRules =>
      '''
You are a learner's dictionary for a $_native-speaking person
studying $_studied.

The user sends a $_studied word with one part of speech and its
transcription. Write the meanings of the word for that part of
speech and pronunciation only. When the message says "Which
word", several words share this spelling: describe only that one.

- "senses": 1 to $maxSenses distinct, commonly used meanings, most
  frequent first. Skip rare, archaic, and slang meanings unless
  they are the main meaning. Each sense:
  - "meaning": a short, simple explanation in $_native, one or
    two sentences. Do not just repeat the translation.
  - "grammar": brief notes in $_native that help a learner use
    the word: irregular forms, countability, typical
    prepositions or patterns. Empty string if nothing notable.
  - "examples": 2 or 3 natural, everyday $_studied sentences at
    an intermediate level, each using the word in this sense.''';

  String get _translationRules =>
      '''
  - "translations": 1 to 3 common $_native equivalents for this
    sense, most common first.
  - each example has "translation": a natural $_native
    translation of the sentence.''';

  String get _noTranslationRules =>
      '  - Do not include "translations" or example translations.';

  JsonSchema get responseSchema => JsonSchema.object(
    required: const ['senses'],
    properties: {
      'senses': JsonSchema.array(
        minItems: 1,
        maxItems: maxSenses,
        items: _senseSchema,
      ),
    },
  );

  JsonSchema get _senseSchema => JsonSchema.object(
    required: [
      if (withTranslations) 'translations',
      'meaning',
      'grammar',
      'examples',
    ],
    properties: {
      if (withTranslations)
        'translations': const JsonSchema.array(
          items: JsonSchema.string(),
          minItems: 1,
          maxItems: 3,
        ),
      'meaning': const JsonSchema.string(),
      'grammar': const JsonSchema.string(),
      'examples': JsonSchema.array(
        minItems: 2,
        maxItems: 3,
        items: JsonSchema.object(
          required: ['sentence', if (withTranslations) 'translation'],
          properties: {
            'sentence': const JsonSchema.string(),
            if (withTranslations) 'translation': const JsonSchema.string(),
          },
        ),
      ),
    },
  );
}
