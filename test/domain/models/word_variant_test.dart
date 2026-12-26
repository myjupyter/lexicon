import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/domain/models/gender.dart';
import 'package:lexicon/domain/models/part_of_speech.dart';
import 'package:lexicon/domain/models/word_group.dart';
import 'package:lexicon/domain/models/word_variant.dart';

void main() {
  const variant = WordVariant(
    lemma: 'tour',
    hint: 'башня',
    groups: [
      WordGroup(
        partOfSpeech: PartOfSpeech.noun,
        transcription: '/tuʁ/',
        gender: Gender.feminine,
      ),
    ],
  );

  Map<String, dynamic> roundTrip(Map<String, dynamic> json) =>
      jsonDecode(jsonEncode(json)) as Map<String, dynamic>;

  test('a variant survives a JSON round trip', () {
    expect(WordVariant.fromJson(roundTrip(variant.toJson())), variant);
  });

  test('a placed group keeps its gender and hint through JSON', () {
    final group = variant.hintedGroups.single;

    final restored = WordGroup.fromJson(roundTrip(group.toJson()));

    expect(restored, group);
    expect(restored.gender, Gender.feminine);
    expect(restored.hint, 'башня');
  });

  test('a group without gender or hint stores neither', () {
    const group = WordGroup(
      partOfSpeech: PartOfSpeech.verb,
      transcription: '/rʌn/',
    );

    expect(group.toJson().keys, ['partOfSpeech', 'transcription']);
  });
}
