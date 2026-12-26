import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/language_profile.dart';
import 'package:lexicon/domain/models/part_of_speech.dart';

void main() {
  for (final language in [Language.en, Language.fr]) {
    test('only verbs, nouns and adjectives have details in $language', () {
      final profile = profileFor(language);

      expect(
        PartOfSpeech.values.where((part) => profile.detailsFor(part) != null),
        [PartOfSpeech.noun, PartOfSpeech.verb, PartOfSpeech.adjective],
      );
    });
  }
}
