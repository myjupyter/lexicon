import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/domain/models/practice.dart';
import 'package:lexicon/domain/models/word.dart';
import 'package:lexicon/domain/models/word_group.dart';

import '../../../testing/sample_words.dart';

void main() {
  WordSense sense({required bool isLearning, int? score}) => WordSense(
    meaning: '',
    grammar: '',
    examples: const [],
    isLearning: isLearning,
    progress: score == null
        ? null
        : SenseProgress(senseId: '', score: score, fullStreak: 0, dueDay: 0),
  );

  Word word(List<WordSense> senses) {
    final sample = russianRun().word;
    return sample.copyWith(groups: [sample.groups.single.withSenses(senses)]);
  }

  test('averages the marked senses, rounding down', () {
    expect(
      word([
        sense(isLearning: true, score: 9),
        sense(isLearning: true, score: 2),
      ]).score,
      5,
    );
  });

  test('counts a marked sense never practised as 0', () {
    expect(
      word([sense(isLearning: true, score: 10), sense(isLearning: true)]).score,
      5,
    );
  });

  test('ignores unmarked senses', () {
    expect(
      word([
        sense(isLearning: true, score: 10),
        sense(isLearning: false, score: 2),
      ]).score,
      10,
    );
    expect(word([sense(isLearning: false, score: 2)]).score, isNull);
  });
}
