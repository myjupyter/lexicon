import 'package:lexicon/domain/models/details_spec.dart';
import 'package:lexicon/domain/models/language_profile.dart';
import 'package:lexicon/domain/models/part_of_speech.dart';
import 'package:lexicon/domain/models/languages/en/conjugation.dart';

const _englishVerbForms = [
  FormSpec('past', 'Past', 'the past simple, keeping any particle'),
  FormSpec(
    'past_participle',
    'Past participle',
    'the past participle, keeping any particle',
  ),
  FormSpec(
    'third_person',
    'Third person',
    'the third person singular present, keeping any particle',
  ),
  FormSpec('ing', '-ing form', 'the -ing form, keeping any particle'),
];

const englishProfile = LanguageProfile(
  name: 'English',
  endonym: 'English',
  wrongLanguageMessage: 'This is not an English word',
  partsOfSpeech: [
    PartOfSpeech.noun,
    PartOfSpeech.verb,
    PartOfSpeech.adjective,
    PartOfSpeech.adverb,
    PartOfSpeech.pronoun,
    PartOfSpeech.preposition,
    PartOfSpeech.conjunction,
    PartOfSpeech.interjection,
    PartOfSpeech.determiner,
    PartOfSpeech.phrasalVerb,
    PartOfSpeech.idiom,
    PartOfSpeech.phrase,
  ],
  partOfSpeechRule: '',
  genders: [],
  acceptedExamples: 'e.g. "ran", "give up", "break a leg"',
  acceptedVariants: 'British and American spellings are both "ok".',
  typoRule: '',
  lemmaExamples: '"ran" -> "run", "mice" -> "mouse"',
  variantExamples:
      '  "lie" is two words: to rest (lay, lain) and to say untruths\n'
      '  (lied). "lead" is two words: the metal and to guide.',
  singleVariantExamples: '"run" and "record" each have one variant',
  accent: 'General American',
  accentLabel: 'US',
  conjugation: EnglishConjugation(),
  details: {
    PartOfSpeech.verb: DetailsSpec(
      attributes: [
        AttributeSpec('type', {
          'regular': 'regular',
          'irregular': 'irregular',
          'modal': 'modal',
        }),
        AttributeSpec('transitivity', {
          'transitive': 'transitive',
          'intransitive': 'intransitive',
          'both': 'transitive and intransitive',
        }),
      ],
      forms: _englishVerbForms,
    ),
    PartOfSpeech.phrasalVerb: DetailsSpec(
      attributes: [
        AttributeSpec('type', {'regular': 'regular', 'irregular': 'irregular'}),
        AttributeSpec('transitivity', {
          'transitive': 'transitive',
          'intransitive': 'intransitive',
          'both': 'transitive and intransitive',
        }),
      ],
      forms: _englishVerbForms,
    ),
    PartOfSpeech.noun: DetailsSpec(
      attributes: [
        AttributeSpec('countability', {
          'countable': 'countable',
          'uncountable': 'uncountable',
          'both': 'countable and uncountable',
        }),
      ],
      forms: [FormSpec('plural', 'Plural', 'the plural'), counterpartForm],
    ),
    PartOfSpeech.adjective: DetailsSpec(
      forms: [
        FormSpec('comparative', 'Comparative', 'the comparative'),
        FormSpec('superlative', 'Superlative', 'the superlative'),
      ],
    ),
  },
);
