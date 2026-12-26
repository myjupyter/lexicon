import '../../models/json_schema.dart';
import '../../models/language.dart';
import '../../models/part_of_speech.dart';

class ClassifyPrompt {
  const ClassifyPrompt({required this.studied, required this.native});

  static const maxGroups = 6;

  final Language studied;
  final Language native;

  String get _studied => studied.englishName;

  _LanguageRules get _rules =>
      studied == Language.fr ? _frenchRules : _englishRules;

  String get systemInstruction =>
      '''
You are a learner's dictionary for a ${native.englishName}-speaking person
studying $_studied.

The user sends one $_studied word or short expression. Classify
it and, only if it is valid, list its part-of-speech groups.

CLASSIFY the input into "status":
- "ok": a real $_studied word, inflected form, phrasal verb,
  or common fixed expression (${_rules.acceptedExamples}).
  ${_rules.acceptedVariants}
- "misspelled": a likely typo of a real $_studied word. Put the
  corrected word into "suggestion". Use this only when the
  intended word is clear.${_rules.typoRule}
- "wrong_language": a real word, but not in $_studied.
- "not_a_word": anything else (random letters, numbers, a
  sentence, a personal name).
If status is not "ok", return only "status" (and "suggestion"
for "misspelled").

DESCRIBE the word (status "ok" only):
- "lemma": the dictionary form. For an inflected form, give its
  base (${_rules.lemmaExamples}). For an expression,
  the expression itself.
- "groups": 1 to $maxGroups commonly used part-of-speech groups of the
  lemma, most common first. Each group:
  - "partOfSpeech": one of the allowed values.
  - "transcription": IPA of the lemma as this part of speech, in
    slashes. Use ${_rules.accent}.
  Two groups may share a part of speech only when they are
  pronounced differently (e.g. "lead" the metal and "lead" to
  guide). Skip rare, archaic, and slang uses.

Do not write meanings or examples. Be accurate.''';

  JsonSchema get responseSchema => JsonSchema.object(
    required: const ['status'],
    properties: {
      'status': const JsonSchema.string(
        enumValues: ['ok', 'misspelled', 'wrong_language', 'not_a_word'],
      ),
      'suggestion': const JsonSchema.string(),
      'lemma': const JsonSchema.string(),
      'groups': JsonSchema.array(
        minItems: 1,
        maxItems: maxGroups,
        items: JsonSchema.object(
          required: const ['partOfSpeech', 'transcription'],
          properties: {
            'partOfSpeech': JsonSchema.string(
              enumValues: [for (final value in PartOfSpeech.values) value.code],
            ),
            'transcription': const JsonSchema.string(),
          },
        ),
      ),
    },
  );
}

typedef _LanguageRules = ({
  String acceptedExamples,
  String acceptedVariants,
  String typoRule,
  String lemmaExamples,
  String accent,
});

const _LanguageRules _englishRules = (
  acceptedExamples: 'e.g. "ran", "give up", "break a leg"',
  acceptedVariants: 'British and American spellings are both "ok".',
  typoRule: '',
  lemmaExamples: '"ran" -> "run", "mice" -> "mouse"',
  accent: 'General American',
);

const _LanguageRules _frenchRules = (
  acceptedExamples: 'e.g. "allais", "se souvenir", "avoir faim"',
  acceptedVariants:
      'A word typed with its article, elided or not ("l\'école",\n'
      '  "la maison"), is "ok"; leave the article out of the lemma\n'
      '  ("école", "maison").',
  typoRule:
      '\n  Missing or wrong accents count as a typo ("ecole" -> "école"),\n'
      '  unless the input is itself a French word.',
  lemmaExamples: '"allais" -> "aller", "chevaux" -> "cheval"',
  accent: 'standard French as spoken in France',
);
