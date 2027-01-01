import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/domain/models/gap_task.dart';
import 'package:lexicon/domain/use_cases/practice/gaps/gap_parser.dart';

import '../../../../../testing/model_responses.dart';

void main() {
  List<GapTask> parse(List<Map<String, Object?>> tasks) => parseGapTasks(
    jsonEncode({'tasks': tasks}),
    asked: const [
      (wordId: 'run-id', senseId: 'run-sense'),
      (wordId: 'borrow-id', senseId: 'borrow-sense'),
    ],
  );

  test('reads a usable task', () {
    expect(parse([gapItem(1)]), [
      const GapTask(
        wordId: 'run-id',
        senseId: 'run-sense',
        sentence: 'She ___ to the bus.',
        answer: 'ran',
        distractors: ['sat', 'ate', 'sang'],
        translation: 'Она побежала к автобусу.',
      ),
    ]);
  });

  final rejected = <String, Map<String, Object?>>{
    'no gap': gapItem(1, sentence: 'She ran to the bus.'),
    'two gaps': gapItem(1, sentence: 'She ___ to the ___.'),
    'the answer next to the gap': gapItem(1, sentence: 'Ran? She ___ home.'),
    'two options': gapItem(1, distractors: ['sat', 'ate']),
    'an option equal to the answer': gapItem(1, distractors: ['Ran', 'a', 'b']),
    'repeated options': gapItem(1, distractors: ['sat', 'sat', 'ate']),
    'an empty option': gapItem(1, distractors: ['sat', ' ', 'ate']),
    'no answer': gapItem(1, answer: ''),
    'an unknown id': gapItem(7),
  };

  for (final MapEntry(:key, :value) in rejected.entries) {
    test('rejects a task with $key', () {
      expect(parse([value]), isEmpty);
    });
  }

  test('allows the answer as a part of another word', () {
    expect(parse([gapItem(1, sentence: 'The orange bus ___.')]), hasLength(1));
  });

  test('keeps the usable tasks in the order of the words', () {
    final tasks = parse([
      gapItem(2),
      gapItem(1, sentence: 'No gap.'),
      gapItem(1),
    ]);

    expect([for (final task in tasks) task.wordId], ['run-id', 'borrow-id']);
  });

  test('refuses a response without tasks', () {
    expect(() => parseGapTasks('{}', asked: const []), throwsFormatException);
  });
}
