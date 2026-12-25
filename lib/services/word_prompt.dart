import '../domain/json_schema.dart';
import '../domain/language.dart';
import '../domain/part_of_speech.dart';

class WordPrompt {
  const WordPrompt({required this.studied, required this.native});

  final Language studied;
  final Language native;

  bool get withTranslations => studied != native;

  String get systemInstruction => [
    _classificationRules,
    _entryRules,
    withTranslations ? _translationRules : _noTranslationRules,
    '\nBe concise and accurate. Never invent meanings.',
  ].join('\n');

  String get _studied => studied.englishName;

  String get _native => native.englishName;

  String get _classificationRules =>
      '''
You are a learner's dictionary for a $_native-speaking person
studying $_studied.

The user sends one $_studied word or short expression. First
classify it, then, only if it is valid, write a dictionary entry.

CLASSIFY the input into "status":
- "ok": a real $_studied word, inflected form, phrasal verb,
  or common fixed expression (e.g. "ran", "give up",
  "break a leg"). British and American spellings are both "ok".
- "misspelled": a likely typo of a real $_studied word. Put the
  corrected word into "suggestion". Use this only when the
  intended word is clear.
- "wrong_language": a real word, but not in $_studied.
- "not_a_word": anything else (random letters, numbers, a
  sentence, a personal name).
If status is not "ok", return only "status" (and "suggestion"
for "misspelled"). Do not write an entry.
''';

  String get _entryRules =>
      '''
WRITE THE ENTRY (status "ok" only):
- "lemma": the dictionary form. For an inflected form, give its
  base ("ran" -> "run", "mice" -> "mouse"). For an expression,
  the expression itself.
- "transcription": IPA of the lemma in slashes. For $_studied
  = English use General American.
- "senses": 1 to 5 distinct, commonly used meanings, most
  frequent first. Skip rare, archaic, and slang meanings unless
  they are the main meaning. Each sense:
  - "partOfSpeech": one of the allowed values.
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
    required: const ['status'],
    properties: {
      'status': const JsonSchema.string(
        enumValues: ['ok', 'misspelled', 'wrong_language', 'not_a_word'],
      ),
      'suggestion': const JsonSchema.string(),
      'lemma': const JsonSchema.string(),
      'transcription': const JsonSchema.string(),
      'senses': JsonSchema.array(minItems: 1, maxItems: 5, items: _senseSchema),
    },
  );

  JsonSchema get _senseSchema => JsonSchema.object(
    required: [
      'partOfSpeech',
      if (withTranslations) 'translations',
      'meaning',
      'grammar',
      'examples',
    ],
    properties: {
      'partOfSpeech': JsonSchema.string(
        enumValues: [for (final value in PartOfSpeech.values) value.code],
      ),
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
