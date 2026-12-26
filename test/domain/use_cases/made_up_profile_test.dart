import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/domain/models/conjugation.dart';
import 'package:lexicon/domain/models/details_spec.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/language_profile.dart';
import 'package:lexicon/domain/models/part_of_speech.dart';
import 'package:lexicon/domain/models/word_group.dart';
import 'package:lexicon/domain/use_cases/conjugation/conjugation_prompt.dart';
import 'package:lexicon/domain/use_cases/enrichment/classify_parser.dart';
import 'package:lexicon/domain/use_cases/enrichment/classify_prompt.dart';
import 'package:lexicon/domain/use_cases/enrichment/details_prompt.dart';

import '../../../testing/model_responses.dart';

class _MadeUpConjugation extends ConjugationBuilder {
  const _MadeUpConjugation();

  @override
  List<TableSpec> get requestedTables => const [
    TableSpec('now', 'the now tense', ['mi', 'yu']),
  ];

  @override
  String get formRules => '- said the made-up way.';

  @override
  String get transcriptionRule => 'clicks included';

  @override
  bool covers(GroupDetails details) => true;

  @override
  List<Tense> build({
    required String lemma,
    required GroupDetails details,
    String? transcription,
    ConjugationTables fetched = const {},
  }) => const [];
}

const _spec = DetailsSpec(
  attributes: [
    AttributeSpec('mood', {'calm': 'calm'}),
  ],
  forms: [FormSpec('far', 'Far', 'the far form')],
);

const _madeUp = LanguageProfile(
  name: 'Zorgish',
  endonym: 'Zorg',
  wrongLanguageMessage: 'This is not a Zorgish word',
  partsOfSpeech: [PartOfSpeech.noun, PartOfSpeech.verb],
  partOfSpeechRule: '',
  genders: [],
  acceptedExamples: 'e.g. "zug"',
  acceptedVariants: 'Both spellings are "ok".',
  typoRule: '',
  lemmaExamples: '"zugs" -> "zug"',
  variantExamples: '  "zag" is two words.',
  singleVariantExamples: '"zog" has one variant',
  accent: 'Northern Zorgish',
  accentLabel: 'ZG',
  conjugation: _MadeUpConjugation(),
  details: {PartOfSpeech.verb: _spec},
);

void main() {
  final otherLanguages = RegExp(
    r'\b(English|French|American|British|phrasal|run|record|que|il|ils|'
    r'liaisons)\b|phrasal_verb|masculine',
  );

  test('requests carry no text of another language', () {
    const classify = ClassifyPrompt(studied: _madeUp, native: Language.ru);
    const details = DetailsPrompt(
      studied: _madeUp,
      native: Language.ru,
      spec: _spec,
    );
    const conjugation = ConjugationPrompt(studied: _madeUp);

    for (final request in [
      classify.systemInstruction,
      jsonEncode(classify.responseSchema.toMap()),
      details.systemInstruction,
      jsonEncode(details.responseSchema.toMap()),
      conjugation.systemInstruction,
      jsonEncode(conjugation.responseSchema.toMap()),
    ]) {
      expect(otherLanguages.allMatches(request).map((m) => m[0]), isEmpty);
    }
  });

  test('rejects a part of speech the language does not have', () {
    final response = classifyResponse(groups: const [('adverb', '/zug/')]);

    expect(
      () => const ClassifyParser(_madeUp).parse(jsonEncode(response)),
      throwsFormatException,
    );
  });
}
