import '../../details_spec.dart';
import '../../language_profile.dart';
import '../../part_of_speech.dart';
import 'conjugation.dart';

const _englishVerbForms = [
  FormSpec('past', 'the past simple, keeping any particle'),
  FormSpec('past_participle', 'the past participle, keeping any particle'),
  FormSpec(
    'third_person',
    'the third person singular present, keeping any particle',
  ),
  FormSpec('ing', 'the -ing form, keeping any particle'),
];

const englishProfile = LanguageProfile(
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
      forms: [FormSpec('plural', 'the plural'), counterpartForm],
    ),
    PartOfSpeech.adjective: DetailsSpec(
      forms: [
        FormSpec('comparative', 'the comparative'),
        FormSpec('superlative', 'the superlative'),
      ],
    ),
  },
);
