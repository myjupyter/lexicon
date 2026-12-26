import '../../details_spec.dart';
import '../../language_profile.dart';
import '../../part_of_speech.dart';
import 'conjugation.dart';

const frenchProfile = LanguageProfile(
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
      forms: [FormSpec('plural', 'the plural'), counterpartForm],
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
