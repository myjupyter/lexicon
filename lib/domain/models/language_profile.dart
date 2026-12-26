import 'conjugation.dart';
import 'details_spec.dart';
import 'english_conjugation.dart';
import 'french_conjugation.dart';
import 'language.dart';
import 'part_of_speech.dart';
import 'word_group.dart';

class LanguageProfile {
  const LanguageProfile({
    required this.acceptedExamples,
    required this.acceptedVariants,
    required this.typoRule,
    required this.lemmaExamples,
    required this.variantExamples,
    required this.accent,
    required this.accentLabel,
    required this.hasNounGender,
    required this.conjugation,
    required this._details,
  });

  final String acceptedExamples;
  final String acceptedVariants;
  final String typoRule;
  final String lemmaExamples;
  final String variantExamples;
  final String accent;
  final String accentLabel;
  final bool hasNounGender;
  final ConjugationBuilder? conjugation;
  final Map<PartOfSpeech, DetailsSpec> _details;

  DetailsSpec? detailsFor(PartOfSpeech partOfSpeech) => _details[partOfSpeech];
}

LanguageProfile profileFor(Language language) => switch (language) {
  Language.en => _english,
  Language.fr => _french,
  Language.ru => throw UnsupportedError('Russian is not a studied language'),
};

ConjugationBuilder? conjugationFor(Language language, WordGroup group) {
  const conjugated = {PartOfSpeech.verb, PartOfSpeech.phrasalVerb};
  if (!conjugated.contains(group.partOfSpeech)) return null;
  final details = group.details;
  final builder = profileFor(language).conjugation;
  if (details == null || builder == null || !builder.covers(details)) {
    return null;
  }
  return builder;
}

const _counterpart = 'the noun for the same role or animal of the other gender';

const _englishVerbForms = [
  FormSpec('past', 'the past simple, keeping any particle'),
  FormSpec('past_participle', 'the past participle, keeping any particle'),
  FormSpec(
    'third_person',
    'the third person singular present, keeping any particle',
  ),
  FormSpec('ing', 'the -ing form, keeping any particle'),
];

const _english = LanguageProfile(
  acceptedExamples: 'e.g. "ran", "give up", "break a leg"',
  acceptedVariants: 'British and American spellings are both "ok".',
  typoRule: '',
  lemmaExamples: '"ran" -> "run", "mice" -> "mouse"',
  variantExamples:
      '  "lie" is two words: to rest (lay, lain) and to say untruths\n'
      '  (lied). "lead" is two words: the metal and to guide.',
  accent: 'General American',
  accentLabel: 'US',
  hasNounGender: false,
  conjugation: EnglishConjugation(),
  details: {
    PartOfSpeech.verb: DetailsSpec(
      attributes: [
        AttributeSpec('type', ['regular', 'irregular', 'modal']),
        AttributeSpec('transitivity', ['transitive', 'intransitive', 'both']),
      ],
      forms: _englishVerbForms,
    ),
    PartOfSpeech.phrasalVerb: DetailsSpec(
      attributes: [
        AttributeSpec('type', ['regular', 'irregular']),
        AttributeSpec('transitivity', ['transitive', 'intransitive', 'both']),
      ],
      forms: _englishVerbForms,
    ),
    PartOfSpeech.noun: DetailsSpec(
      attributes: [
        AttributeSpec('countability', ['countable', 'uncountable', 'both']),
      ],
      forms: [
        FormSpec('plural', 'the plural'),
        FormSpec('counterpart', _counterpart),
      ],
    ),
    PartOfSpeech.adjective: DetailsSpec(
      forms: [
        FormSpec('comparative', 'the comparative'),
        FormSpec('superlative', 'the superlative'),
      ],
    ),
  },
);

const _french = LanguageProfile(
  acceptedExamples: 'e.g. "allais", "se souvenir", "avoir faim"',
  acceptedVariants:
      'A word typed with its article, elided or not ("l\'école",\n'
      '  "la maison"), is "ok"; leave the article out of the lemma\n'
      '  ("école", "maison").',
  typoRule:
      '\n  Missing or wrong accents count as a typo ("ecole" -> "école"),\n'
      '  unless the input is itself a French word.',
  lemmaExamples: '"allais" -> "aller", "chevaux" -> "cheval"',
  variantExamples:
      '  "tour" is two words: "le tour" (masculine) and "la tour"\n'
      '  (feminine). "suis" is two words: a form of "être" and a form\n'
      '  of "suivre".',
  accent: 'standard French as spoken in France',
  accentLabel: 'FR',
  hasNounGender: true,
  conjugation: FrenchConjugation(),
  details: {
    PartOfSpeech.verb: DetailsSpec(
      attributes: [
        AttributeSpec('group', ['first', 'second', 'third']),
        AttributeSpec('auxiliary', ['avoir', 'être', 'both']),
        AttributeSpec('pronominal', ['yes', 'no']),
      ],
      forms: [
        FormSpec('past_participle', 'the past participle'),
        FormSpec('present_participle', 'the present participle'),
      ],
    ),
    PartOfSpeech.noun: DetailsSpec(
      forms: [
        FormSpec('plural', 'the plural'),
        FormSpec('counterpart', _counterpart),
      ],
    ),
    PartOfSpeech.adjective: DetailsSpec(
      forms: [
        FormSpec('masculine_singular', 'the masculine singular'),
        FormSpec('feminine_singular', 'the feminine singular'),
        FormSpec('masculine_plural', 'the masculine plural'),
        FormSpec('feminine_plural', 'the feminine plural'),
      ],
    ),
  },
);
