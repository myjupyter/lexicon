import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/language_profile.dart';
import 'package:lexicon/domain/models/part_of_speech.dart';

void main() {
  const details = {
    Language.en: [
      PartOfSpeech.noun,
      PartOfSpeech.verb,
      PartOfSpeech.adjective,
      PartOfSpeech.phrasalVerb,
    ],
    Language.fr: [PartOfSpeech.noun, PartOfSpeech.verb, PartOfSpeech.adjective],
  };
  for (final MapEntry(key: language, value: parts) in details.entries) {
    test('lists the parts of speech with details in $language', () {
      final profile = profileFor(language);

      expect(
        PartOfSpeech.values.where((part) => profile.detailsFor(part) != null),
        parts,
      );
    });
  }
}
