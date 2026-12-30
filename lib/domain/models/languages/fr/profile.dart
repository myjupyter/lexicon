import 'package:lexicon/domain/models/details_spec.dart';
import 'package:lexicon/domain/models/gender.dart';
import 'package:lexicon/domain/models/language_profile.dart';
import 'package:lexicon/domain/models/part_of_speech.dart';
import 'package:lexicon/domain/models/languages/fr/conjugation.dart';

const frenchProfile = LanguageProfile(
  name: 'French',
  endonym: 'Français',
  wrongLanguageMessage: 'This is not a French word',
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
    PartOfSpeech.idiom,
    PartOfSpeech.phrase,
  ],
  partOfSpeechRule:
      '\n  A verb with its preposition ("penser à") is a "verb"; keep the\n'
      '  preposition in the lemma.',
  genders: [Gender.masculine, Gender.feminine, Gender.masculineOrFeminine],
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
  singleVariantExamples: '"run" and "record" each have one variant',
  accent: 'standard French as spoken in France',
  accentLabel: 'FR',
  conjugation: FrenchConjugation(),
  details: {
    PartOfSpeech.verb: DetailsSpec(
      attributes: [
        AttributeSpec('group', {
          'first': 'first group',
          'second': 'second group',
          'third': 'third group',
        }),
        AttributeSpec('auxiliary', {
          'avoir': 'with avoir',
          'être': 'with être',
          'both': 'with avoir or être',
        }),
        AttributeSpec('pronominal', {
          'yes': 'pronominal',
          'no': 'not pronominal',
        }),
      ],
      forms: [
        FormSpec('past_participle', 'Past participle', 'the past participle'),
        FormSpec(
          'present_participle',
          'Present participle',
          'the present participle',
        ),
      ],
    ),
    PartOfSpeech.noun: DetailsSpec(
      forms: [FormSpec('plural', 'Plural', 'the plural'), counterpartForm],
    ),
    PartOfSpeech.adjective: DetailsSpec(
      forms: [
        FormSpec(
          'masculine_singular',
          'Masculine singular',
          'the masculine singular',
        ),
        FormSpec(
          'feminine_singular',
          'Feminine singular',
          'the feminine singular',
        ),
        FormSpec(
          'masculine_plural',
          'Masculine plural',
          'the masculine plural',
        ),
        FormSpec('feminine_plural', 'Feminine plural', 'the feminine plural'),
      ],
    ),
  },
);
