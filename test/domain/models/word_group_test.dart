import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/domain/models/part_of_speech.dart';
import 'package:lexicon/domain/models/word_entry.dart';
import 'package:lexicon/domain/models/word_group.dart';

void main() {
  WordGroup roundTrip(WordGroup group) => WordGroup.fromJson(
    jsonDecode(jsonEncode(group.toJson())) as Map<String, dynamic>,
  );

  const unfilled = WordGroup(
    partOfSpeech: PartOfSpeech.noun,
    transcription: '/ˈrɛkərd/',
  );

  test('survives a round trip before its senses are filled', () {
    expect(unfilled.toJson(), isNot(contains('senses')));
    expect(roundTrip(unfilled), unfilled);
  });

  test('survives a round trip with senses', () {
    final filled = unfilled.withSenses(const [
      WordSense(
        translations: ['запись'],
        meaning: 'Записанные сведения.',
        grammar: '',
        examples: [
          Example(sentence: 'Keep a record.', translation: 'Ведите запись.'),
        ],
      ),
    ]);

    expect(roundTrip(filled), filled);
    expect(filled, isNot(unfilled));
  });
}
