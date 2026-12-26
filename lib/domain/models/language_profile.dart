import 'language.dart';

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
  });

  final String acceptedExamples;
  final String acceptedVariants;
  final String typoRule;
  final String lemmaExamples;
  final String variantExamples;
  final String accent;
  final String accentLabel;
  final bool hasNounGender;
}

LanguageProfile profileFor(Language language) => switch (language) {
  Language.en => _english,
  Language.fr => _french,
  Language.ru => throw UnsupportedError('Russian is not a studied language'),
};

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
);
