import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/domain/models/practice.dart';
import 'package:lexicon/domain/use_cases/practice/scoring.dart';

void main() {
  final now = DateTime(2026, 3, 10, 22);
  final today = practiceDay(now);

  SenseProgress progress(
    int score, {
    int fullStreak = 0,
    int confirmations = 0,
    bool learned = false,
    int? lastScoredDay,
  }) => SenseProgress(
    senseId: 'sense',
    score: score,
    fullStreak: fullStreak,
    confirmations: confirmations,
    dueDay: today,
    lastScoredDay: lastScoredDay,
    learnedAt: learned ? DateTime(2026) : null,
  );

  SenseProgress onANewDay(SenseProgress progress) => SenseProgress(
    senseId: progress.senseId,
    score: progress.score,
    fullStreak: progress.fullStreak,
    confirmations: progress.confirmations,
    dueDay: progress.dueDay,
    dueDays: progress.dueDays,
    lastScoredDay: today - 1,
    learnedAt: progress.learnedAt,
  );

  PracticeUpdate answer(
    SenseProgress? current,
    ReviewResult result, {
    PracticeMode mode = PracticeMode.portion,
    ExerciseType exercise = ExerciseType.cards,
    LearningGoal goal = const LearningGoal(),
  }) => scoreAnswer(
    current,
    senseId: 'sense',
    exercise: exercise,
    result: result,
    mode: mode,
    goal: goal,
    now: now,
  );

  const cardsOnly = LearningGoal(exercises: {ExerciseType.cards});

  test('a failure costs more in Cards than in Fill the gaps', () {
    final cards = answer(progress(6), ReviewResult.revealed);
    final gaps = answer(
      progress(6),
      ReviewResult.revealed,
      exercise: ExerciseType.gaps,
    );

    expect(cards.progress!.score, 2);
    expect(cards.event.scoreBefore, 6);
    expect(cards.event.scoreAfter, 2);
    expect(gaps.progress!.score, 4);
  });

  test('a score never goes below 0', () {
    expect(answer(null, ReviewResult.revealed).progress!.score, 0);
    expect(answer(progress(2), ReviewResult.revealed).progress!.score, 0);
  });

  test('a right answer stops at the ceiling of what was asked', () {
    int scored(int score, ReviewResult result, ExerciseType exercise) =>
        answer(progress(score), result, exercise: exercise).progress!.score;

    expect(scored(5, ReviewResult.typed, ExerciseType.cards), 6);
    expect(scored(7, ReviewResult.typed, ExerciseType.gaps), 8);
    expect(scored(2, ReviewResult.chosen, ExerciseType.gaps), 3);
    expect(scored(3, ReviewResult.chosen, ExerciseType.cards), 3);
  });

  test('a right answer never lowers a score above the ceiling', () {
    final update = answer(progress(7), ReviewResult.chosen);

    expect(update.progress!.score, 7);
    expect(update.progress!.lastScoredDay, today);
  });

  test('a failed sense is due the next day', () {
    final failed = answer(
      progress(8),
      ReviewResult.revealed,
      exercise: ExerciseType.gaps,
    ).progress!;

    expect(failed.score, 6);
    expect(failed.dueDayIn(ExerciseType.gaps), today + 1);
  });

  test('intervals grow with the whole part of the points', () {
    expect(
      [for (var score = 0; score <= 10; score++) intervalDays(score)],
      [1, 1, 2, 2, 4, 4, 9, 9, 21, 21, 21],
    );
  });

  test('a word moving from 2 to 2.5 points returns in 4 days', () {
    expect(
      answer(
        progress(4),
        ReviewResult.hinted,
      ).progress!.dueDayIn(ExerciseType.cards),
      today + 4,
    );
  });

  test('an evening answer is due on a following morning', () {
    final due = answer(
      null,
      ReviewResult.revealed,
    ).progress!.dueDayIn(ExerciseType.cards);

    expect(due, practiceDay(DateTime(2026, 3, 11, 7)));
  });

  test('is learned at the goal after two full answers', () {
    final first = answer(
      progress(6),
      ReviewResult.typed,
      exercise: ExerciseType.gaps,
    ).progress!;
    final second = answer(
      onANewDay(first),
      ReviewResult.typed,
      exercise: ExerciseType.gaps,
    ).progress!;

    expect(first.isLearned, isFalse);
    expect(second.score, 8);
    expect(second.isLearned, isTrue);
  });

  test('Cards alone never learns with a goal of 8', () {
    var current = progress(4);
    for (var i = 0; i < 4; i++) {
      current = onANewDay(answer(current, ReviewResult.typed).progress!);
    }

    expect(current.score, 6);
    expect(current.isLearned, isFalse);
  });

  test('helped answers alone never make a sense learned', () {
    var current = progress(4);
    for (var i = 0; i < 4; i++) {
      current = onANewDay(
        answer(current, ReviewResult.hinted, goal: cardsOnly).progress!,
      );
    }

    expect(current.score, 6);
    expect(current.isLearned, isFalse);
  });

  test('counts full answers at the ceiling as confirmations', () {
    final reached = answer(progress(4), ReviewResult.typed).progress!;
    final once = answer(onANewDay(reached), ReviewResult.typed).progress!;
    final helped = answer(onANewDay(once), ReviewResult.hinted).progress!;
    final twice = answer(onANewDay(helped), ReviewResult.typed).progress!;

    expect(reached.confirmations, 0);
    expect(once.confirmations, 1);
    expect(helped.confirmations, 1);
    expect(twice.confirmations, 2);
  });

  test('a changed score or a failure restarts the confirmations', () {
    final confirmed = progress(6, confirmations: 2);

    final raised = answer(
      confirmed,
      ReviewResult.typed,
      exercise: ExerciseType.gaps,
    );
    final failed = answer(confirmed, ReviewResult.revealed);

    expect(raised.progress!.confirmations, 0);
    expect(failed.progress!.confirmations, 0);
  });

  test('the goal needs its extra repetitions', () {
    const goal = LearningGoal(
      exercises: {ExerciseType.cards},
      extraRepetitions: 2,
    );
    var current = progress(4, fullStreak: 1);
    final learned = <bool>[];
    for (var i = 0; i < 3; i++) {
      current = answer(current, ReviewResult.typed, goal: goal).progress!;
      learned.add(current.isLearned);
      current = onANewDay(current);
    }

    expect(learned, [false, false, true]);
  });

  test('a passed check keeps the sense learned', () {
    final update = answer(
      progress(8, fullStreak: 2, learned: true),
      ReviewResult.typed,
      goal: const LearningGoal(extraRepetitions: 3),
    );

    expect(update.progress!.isLearned, isTrue);
    expect(update.event.isCheck, isTrue);
  });

  test('a check below 1 makes the sense not learned', () {
    final learned = progress(8, fullStreak: 2, learned: true);

    expect(answer(learned, ReviewResult.hinted).progress!.isLearned, isFalse);
    final failed = answer(learned, ReviewResult.revealed).progress!;
    expect(failed.score, 4);
    expect(failed.isLearned, isFalse);
  });

  test('a check is due after the chosen days and never when off', () {
    final learned = progress(10, learned: true, lastScoredDay: today - 30);

    expect(isCheckDue(learned, checkLearnedDays: 30, today: today), isTrue);
    expect(isCheckDue(learned, checkLearnedDays: 31, today: today), isFalse);
    expect(isCheckDue(learned, checkLearnedDays: null, today: today), isFalse);
  });

  test('a repeat never changes progress', () {
    for (final result in [ReviewResult.typed, ReviewResult.revealed]) {
      final update = answer(progress(4), result, mode: PracticeMode.repeat);

      expect(update.progress, isNull);
      expect(update.event.scoreAfter, 4);
    }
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
    final update = forgetSense(
      progress(10, fullStreak: 2, learned: true),
      senseId: 'sense',
      now: now,
    );

    expect(update.progress!.score, 0);
    expect(update.progress!.isLearned, isFalse);
    expect(update.progress!.dueDay, today);
    expect(update.event.result, ReviewResult.forgotten);
    expect(update.event.mode, isNull);
  });

  test('a second right answer of the day changes only the schedule', () {
    final first = answer(null, ReviewResult.hinted).progress!;
    final second = answer(
      first,
      ReviewResult.typed,
      exercise: ExerciseType.gaps,
    ).progress!;

    expect(second.score, 1);
    expect(second.fullStreak, 0);
    expect(second.dueDayIn(ExerciseType.cards), today + 1);
    expect(second.dueDayIn(ExerciseType.gaps), today + 1);
  });

  test('a failure counts even after a right answer of the day', () {
    final first = answer(progress(4), ReviewResult.typed).progress!;
    final failed = answer(
      first,
      ReviewResult.revealed,
      exercise: ExerciseType.gaps,
    ).progress!;

    expect(failed.score, 4);
    expect(failed.dueDayIn(ExerciseType.cards), today + 1);
    expect(failed.dueDayIn(ExerciseType.gaps), today + 1);
  });

  test('another exercise can ask a sense on the day it was started', () {
    final first = answer(null, ReviewResult.typed).progress!;

    expect(first.dueDayIn(ExerciseType.cards), today + 2);
    expect(first.dueDayIn(ExerciseType.gaps), today);
  });

  test('a forgotten sense rises again the same day', () {
    final forgotten = forgetSense(
      progress(6, lastScoredDay: today),
      senseId: 'sense',
      now: now,
    ).progress!;

    expect(forgotten.lastScoredDay, isNull);
  });
}
