import 'conjugation.dart';
import 'details_spec.dart';
import 'gender.dart';
import 'language.dart';
import 'languages/en/profile.dart';
import 'languages/fr/profile.dart';
import 'part_of_speech.dart';
import 'word_group.dart';

class LanguageProfile {
  const LanguageProfile({
    required this.name,
    required this.endonym,
    required this.wrongLanguageMessage,
    required this.partsOfSpeech,
    required this.partOfSpeechRule,
    required this.genders,
    required this.acceptedExamples,
    required this.acceptedVariants,
    required this.typoRule,
    required this.lemmaExamples,
    required this.variantExamples,
    required this.singleVariantExamples,
    required this.accent,
    required this.accentLabel,
    required this.conjugation,
    required this._details,
  });

  final String name;
  final String endonym;
  final String wrongLanguageMessage;
  final List<PartOfSpeech> partsOfSpeech;
  final String partOfSpeechRule;
  final List<Gender> genders;
  final String acceptedExamples;
  final String acceptedVariants;
  final String typoRule;
  final String lemmaExamples;
  final String variantExamples;
  final String singleVariantExamples;
  final String accent;
  final String accentLabel;
  final ConjugationBuilder? conjugation;
  final Map<PartOfSpeech, DetailsSpec> _details;

  bool get hasNounGender => genders.isNotEmpty;

  DetailsSpec? detailsFor(PartOfSpeech partOfSpeech) => _details[partOfSpeech];
}

LanguageProfile profileFor(Language language) => switch (language) {
  Language.en => englishProfile,
  Language.fr => frenchProfile,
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
