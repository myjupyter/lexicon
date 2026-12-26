import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/domain/models/practice.dart';
import 'package:lexicon/domain/use_cases/practice/scoring.dart';

void main() {
  final now = DateTime(2026, 3, 10, 22);
  final today = practiceDay(now);

  WordProgress progress(
    int halfPoints, {
    int fullStreak = 0,
    bool learned = false,
    int? lastScoredDay,
  }) => WordProgress(
    wordId: 'word',
    exercise: ExerciseType.cards,
    halfPoints: halfPoints,
    fullStreak: fullStreak,
    dueDay: today,
    lastScoredDay: lastScoredDay,
    learnedAt: learned ? DateTime(2026) : null,
  );

  PracticeUpdate answer(
    WordProgress? current,
    ReviewResult result, {
    PracticeMode mode = PracticeMode.portion,
  }) => scoreAnswer(
    current,
    wordId: 'word',
    exercise: ExerciseType.cards,
    result: result,
    mode: mode,
    now: now,
  );

  test('a forgotten word with 4 points has 2 points', () {
    final update = answer(progress(8), ReviewResult.revealed);

    expect(update.progress!.halfPoints, 4);
    expect(update.event.halfPointsBefore, 8);
    expect(update.event.halfPointsAfter, 4);
  });

  test('points stay between 0 and 5', () {
    expect(answer(null, ReviewResult.revealed).progress!.halfPoints, 0);
    expect(answer(progress(10), ReviewResult.typed).progress!.halfPoints, 10);
  });

  test('intervals grow with the whole part of the points', () {
    expect(
      [for (var halves = 0; halves <= 10; halves++) intervalDays(halves)],
      [1, 1, 2, 2, 4, 4, 9, 9, 21, 21, 21],
    );
  });

  test('a word moving from 2 to 2.5 points returns in 4 days', () {
    expect(
      answer(progress(4), ReviewResult.hinted).progress!.dueDay,
      today + 4,
    );
  });

  test('an evening answer is due on a following morning', () {
    final due = answer(null, ReviewResult.revealed).progress!.dueDay;

    expect(due, practiceDay(DateTime(2026, 3, 11, 7)));
  });

  test('is learned at 5 points after two full answers', () {
    final first = answer(progress(8), ReviewResult.typed).progress!;
    final second = answer(first, ReviewResult.typed).progress!;

    expect(first.isLearned, isFalse);
    expect(second.isLearned, isTrue);
  });

  test('helped answers alone never make a word learned', () {
    var current = progress(8);
    for (var i = 0; i < 4; i++) {
      current = answer(current, ReviewResult.chosen).progress!;
    }

    expect(current.halfPoints, 10);
    expect(current.isLearned, isFalse);
  });

  test('a passed check keeps the word learned', () {
    final update = answer(
      progress(10, fullStreak: 2, learned: true),
      ReviewResult.typed,
    );

    expect(update.progress!.isLearned, isTrue);
    expect(update.event.isCheck, isTrue);
  });

  test('a check below 1 makes the word not learned', () {
    final learned = progress(10, fullStreak: 2, learned: true);

    expect(answer(learned, ReviewResult.hinted).progress!.isLearned, isFalse);
    final failed = answer(learned, ReviewResult.revealed).progress!;
    expect(failed.halfPoints, 6);
    expect(failed.isLearned, isFalse);
  });

  test('a check is due after the chosen days and never when off', () {
    final learned = progress(10, learned: true, lastScoredDay: today - 30);

    expect(isCheckDue(learned, checkLearnedDays: 30, today: today), isTrue);
    expect(isCheckDue(learned, checkLearnedDays: 31, today: today), isFalse);
    expect(isCheckDue(learned, checkLearnedDays: null, today: today), isFalse);
  });

  test('a repeat changes progress only with a score of 0', () {
    ReviewResult result = ReviewResult.typed;
    final kept = answer(progress(4), result, mode: PracticeMode.repeat);
    result = ReviewResult.wrongChoice;
    final lost = answer(progress(4), result, mode: PracticeMode.repeat);

    expect(kept.progress, isNull);
    expect(kept.event.halfPointsAfter, 4);
    expect(lost.progress!.halfPoints, 0);
  });

  test('a second look never changes progress', () {
    final update = answer(
      progress(4),
      ReviewResult.typed,
      mode: PracticeMode.secondLook,
    );

    expect(update.progress, isNull);
  });

  test('forgetting restarts a learned word today', () {
    final update = forgetWord(progress(10, fullStreak: 2, learned: true), now);

    expect(update.progress!.halfPoints, 0);
    expect(update.progress!.isLearned, isFalse);
    expect(update.progress!.dueDay, today);
    expect(update.event.result, ReviewResult.forgotten);
    expect(update.event.mode, isNull);
  });
}
