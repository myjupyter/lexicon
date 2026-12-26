import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/domain/models/analysis_result.dart';
import 'package:lexicon/domain/models/word_entry.dart';

import '../../../testing/sample_words.dart';

void main() {
  test('entries with the same content are equal', () {
    expect(russianRun(), russianRun());
    expect(russianRun().hashCode, russianRun().hashCode);
    expect(russianRun(), isNot(russianRun(lemma: 'runs')));
  });

  test('analysis results compare by content', () {
    expect(const Misspelled('receive'), Misspelled('receive'));
    expect(const Misspelled('receive'), isNot(const Misspelled('recede')));
    expect(Analyzed(russianRun()), Analyzed(russianRun()));
  });

  for (final entry in [russianRun(), englishReceive()]) {
    test('${entry.lemma} survives a JSON round trip', () {
      final json = jsonDecode(jsonEncode(entry.toJson()));

      expect(WordEntry.fromJson(json as Map<String, dynamic>), entry);
    });
  }
}
