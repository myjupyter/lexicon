import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/domain/models/practice.dart';
import 'package:lexicon/domain/use_cases/practice/sense_choice.dart';

void main() {
  const today = 1000;

  MarkedSense fresh(String id) => (id: id, progress: null);

  MarkedSense practised(
    String id, {
    int dueDay = today + 1,
    int score = 2,
    int lastScoredDay = today - 40,
    bool learned = false,
  }) => (
    id: id,
    progress: SenseProgress(
      senseId: id,
      score: score,
      fullStreak: 0,
      dueDay: dueDay,
      lastScoredDay: lastScoredDay,
      learnedAt: learned ? DateTime(2026) : null,
    ),
  );

  String? asked(
    List<MarkedSense> marked, {
    Set<String> answered = const {},
    bool practisedOnly = false,
  }) => askedSense(
    marked,
    today: today,
    checkLearnedDays: 30,
    answered: answered,
    practisedOnly: practisedOnly,
  )?.id;

  test('takes the sense answered here today before an overdue one', () {
    expect(
      asked(
        [
          practised('overdue', dueDay: today - 9),
          practised('answered', lastScoredDay: today),
          fresh('new'),
        ],
        answered: {'answered'},
      ),
      'answered',
    );
  });

  test('passes over a sense answered in another exercise today', () {
    expect(
      asked([
        practised('elsewhere', lastScoredDay: today),
        practised('overdue', dueDay: today - 1),
      ]),
      'overdue',
    );
  });

  test('takes the most overdue sense, then a new one, then a check', () {
    final check = practised('check', learned: true, dueDay: today - 5);
    final later = practised('later', dueDay: today - 1);
    final sooner = practised('sooner', dueDay: today - 3);

    expect(asked([check, fresh('new'), later, sooner]), 'sooner');
    expect(asked([check, fresh('new')]), 'new');
    expect(asked([practised('waiting'), check]), 'check');
  });

  test('repeats only a practised sense, the weakest first', () {
    expect(
      asked([
        fresh('new'),
        practised('strong', score: 8),
        practised('weak', score: 1),
      ], practisedOnly: true),
      'weak',
    );
    expect(asked([fresh('new')], practisedOnly: true), isNull);
  });
}
