import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/language_profile.dart';
import 'package:lexicon/domain/models/part_of_speech.dart';
import 'package:lexicon/ui/core/detail_labels.dart';

void main() {
  final specs = [
    for (final language in [Language.en, Language.fr])
      for (final partOfSpeech in PartOfSpeech.values)
        ?profileFor(language).detailsFor(partOfSpeech),
  ];

  test('every declared attribute value has a label', () {
    for (final attribute in specs.expand((spec) => spec.attributes)) {
      for (final value in attribute.values) {
        expect(
          attributeLabel(attribute.key, value),
          isNotNull,
          reason: '${attribute.key}: $value',
        );
      }
    }
  });

  test('every declared form has a label', () {
    for (final form in specs.expand((spec) => spec.forms)) {
      expect(formLabel(form.key), isNotNull, reason: form.key);
    }
  });
}
