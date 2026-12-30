import 'package:lexicon/domain/models/json_schema.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/language_profile.dart';
import 'package:lexicon/domain/models/part_of_speech.dart';

class ClassifyPrompt {
  const ClassifyPrompt({
    required this.studied,
    required this.native,
    this.withText = false,
  });

  static const maxVariants = 4;
  static const maxGroups = 6;

  final LanguageProfile studied;
  final Language native;
  final bool withText;

  String get _studied => studied.name;

  String get _phrasalVerbKind =>
      studied.partsOfSpeech.contains(PartOfSpeech.phrasalVerb)
      ? ' phrasal verb,'
      : '';

  String get _genderRule => studied.hasNounGender
      ? '\n  - "gender": required for every noun, the gender of this word.'
      : '';

  String get _textRule => withText
      ? '''


The user picked the input from a text, sent after "Text:". Its words
may stand apart there or be in another form, as "gave it up" for
"give up". Judge the input by its use in that text. List every
variant as described above, and set "usedInText" to true on each
variant the text can mean there and false on the others. When the
text fits several variants, set it on each of them.'''
      : '';

  String get systemInstruction =>
      '''
You are a learner's dictionary for a ${native.englishName}-speaking person
studying $_studied.

The user sends one $_studied word or short expression. Classify
it and, only if it is valid, list the words behind that spelling.

CLASSIFY the input into "status":
- "ok": a real $_studied word, inflected form,$_phrasalVerbKind
  or common fixed expression (${studied.acceptedExamples}).
  ${studied.acceptedVariants}
- "misspelled": a likely typo of a real $_studied word. Put the
  corrected word into "suggestion". Use this only when the
  intended word is clear.${studied.typoRule}
- "wrong_language": a real word, but not in $_studied.
- "not_a_word": anything else (random letters, numbers, a
  sentence, a personal name).
If status is not "ok", return only "status" (and "suggestion"
for "misspelled").

FIND the words (status "ok" only):
"variants": 1 to $maxVariants distinct, commonly used words written
exactly like the input, most common first. Two variants are
different words: they differ in dictionary form, inflection,
${studied.hasNounGender ? 'noun gender, ' : ''}or origin. Different meanings or parts of speech of one word
are ONE variant (${studied.singleVariantExamples}). Most
inputs have exactly one.
${studied.variantExamples}

DESCRIBE each variant:
- "lemma": the dictionary form. For an inflected form, give its
  base (${studied.lemmaExamples}). For an expression,
  the expression itself.
- "hint": a few words in ${native.englishName} that tell this word apart
  from the others.
- "groups": 1 to $maxGroups commonly used part-of-speech groups of the
  variant, most common first. Each group:
  - "partOfSpeech": one of the allowed values.${studied.partOfSpeechRule}
  - "transcription": IPA of the lemma as this part of speech, in
    slashes. Use ${studied.accent}.$_genderRule
  Two groups may share a part of speech only when they are
  pronounced differently. Skip rare, archaic, and slang uses.

Do not write meanings or examples. Be accurate.$_textRule''';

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
          required: ['lemma', 'hint', 'groups', if (withText) 'usedInText'],
          properties: {
            'lemma': const JsonSchema.string(),
            'hint': const JsonSchema.string(),
            'groups': JsonSchema.array(
              minItems: 1,
              maxItems: maxGroups,
              items: _groupSchema,
            ),
            if (withText) 'usedInText': const JsonSchema.boolean(),
          },
        ),
      ),
    },
  );

  JsonSchema get _groupSchema => JsonSchema.object(
    required: const ['partOfSpeech', 'transcription'],
    properties: {
      'partOfSpeech': JsonSchema.string(
        enumValues: [for (final value in studied.partsOfSpeech) value.code],
      ),
      'transcription': const JsonSchema.string(),
      if (studied.hasNounGender)
        'gender': JsonSchema.string(
          enumValues: [for (final value in studied.genders) value.code],
        ),
    },
  );
}
