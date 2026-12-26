import '../../models/gender.dart';
import '../../models/json_schema.dart';
import '../../models/language.dart';
import '../../models/language_profile.dart';
import '../../models/part_of_speech.dart';

class ClassifyPrompt {
  const ClassifyPrompt({required this.studied, required this.native});

  static const maxVariants = 4;
  static const maxGroups = 6;

  final Language studied;
  final Language native;

  String get _studied => studied.englishName;

  LanguageProfile get _profile => profileFor(studied);

  String get _genderRule => _profile.hasNounGender
      ? '\n  - "gender": required for every noun, the gender of this word.'
      : '';

  String get systemInstruction =>
      '''
You are a learner's dictionary for a ${native.englishName}-speaking person
studying $_studied.

The user sends one $_studied word or short expression. Classify
it and, only if it is valid, list the words behind that spelling.

CLASSIFY the input into "status":
- "ok": a real $_studied word, inflected form, phrasal verb,
  or common fixed expression (${_profile.acceptedExamples}).
  ${_profile.acceptedVariants}
- "misspelled": a likely typo of a real $_studied word. Put the
  corrected word into "suggestion". Use this only when the
  intended word is clear.${_profile.typoRule}
- "wrong_language": a real word, but not in $_studied.
- "not_a_word": anything else (random letters, numbers, a
  sentence, a personal name).
If status is not "ok", return only "status" (and "suggestion"
for "misspelled").

FIND the words (status "ok" only):
"variants": 1 to $maxVariants distinct, commonly used words written
exactly like the input, most common first. Two variants are
different words: they differ in dictionary form, inflection,
${_profile.hasNounGender ? 'noun gender, ' : ''}or origin. Different meanings or parts of speech of one word
are ONE variant ("run" and "record" each have one variant). Most
inputs have exactly one.
${_profile.variantExamples}

DESCRIBE each variant:
- "lemma": the dictionary form. For an inflected form, give its
  base (${_profile.lemmaExamples}). For an expression,
  the expression itself.
- "hint": a few words in ${native.englishName} that tell this word apart
  from the others.
- "groups": 1 to $maxGroups commonly used part-of-speech groups of the
  variant, most common first. Each group:
  - "partOfSpeech": one of the allowed values.
  - "transcription": IPA of the lemma as this part of speech, in
    slashes. Use ${_profile.accent}.$_genderRule
  Two groups may share a part of speech only when they are
  pronounced differently. Skip rare, archaic, and slang uses.

Do not write meanings or examples. Be accurate.''';

  JsonSchema get responseSchema => JsonSchema.object(
    required: const ['status'],
    properties: {
      'status': const JsonSchema.string(
        enumValues: ['ok', 'misspelled', 'wrong_language', 'not_a_word'],
      ),
      'suggestion': const JsonSchema.string(),
      'variants': JsonSchema.array(
        minItems: 1,
        maxItems: maxVariants,
        items: JsonSchema.object(
          required: const ['lemma', 'hint', 'groups'],
          properties: {
            'lemma': const JsonSchema.string(),
            'hint': const JsonSchema.string(),
            'groups': JsonSchema.array(
              minItems: 1,
              maxItems: maxGroups,
              items: _groupSchema,
            ),
          },
        ),
      ),
    },
  );

  JsonSchema get _groupSchema => JsonSchema.object(
    required: const ['partOfSpeech', 'transcription'],
    properties: {
      'partOfSpeech': JsonSchema.string(
        enumValues: [for (final value in PartOfSpeech.values) value.code],
      ),
      'transcription': const JsonSchema.string(),
      if (_profile.hasNounGender)
        'gender': JsonSchema.string(
          enumValues: [for (final value in Gender.values) value.code],
        ),
    },
  );
}
