import 'dart:math';

import 'package:lexicon/domain/models/practice.dart';

const maxScore = 10;
const _fullAnswersToLearn = 2;
const _intervalDays = [1, 2, 4, 9, 21, 21];

int intervalDays(int score) => _intervalDays[score ~/ 2];

bool changesProgress(PracticeMode mode, ReviewResult result) => switch (mode) {
  PracticeMode.portion || PracticeMode.extra => true,
  PracticeMode.repeat => result.points == 0,
  PracticeMode.secondLook => false,
};

PracticeUpdate scoreAnswer(
  SenseProgress? current, {
  required String senseId,
  required ExerciseType exercise,
  required ReviewResult result,
  required PracticeMode mode,
  required LearningGoal goal,
  required DateTime now,
}) {
  final before = current?.score ?? 0;
  final progress = changesProgress(mode, result)
      ? _scored(current, senseId, exercise, result, goal, now)
      : null;
  return (
    progress: progress,
    event: ReviewEvent(
      senseId: senseId,
      exercise: exercise,
      createdAt: now,
      result: result,
      scoreBefore: before,
      scoreAfter: progress?.score ?? before,
      mode: mode,
      isCheck: current?.isLearned ?? false,
    ),
  );
}

bool reachesGoal(SenseProgress progress, LearningGoal goal) =>
    progress.score >= goal.score && progress.fullStreak >= _fullAnswersToLearn;

SenseProgress _scored(
  SenseProgress? current,
  String senseId,
  ExerciseType exercise,
  ReviewResult result,
  LearningGoal goal,
  DateTime now,
) {
  final before = current?.score ?? 0;
  final isFailed = result.points == 0;
  final isFull = result == ReviewResult.typed;
  final ceiling = result.ceiling ?? exercise.ceiling;
  final score = isFailed
      ? max(0, before - exercise.penalty)
      : max(before, min(ceiling, before + result.points));
  final confirmations = current?.confirmations ?? 0;
  final today = practiceDay(now);
  if (!isFailed && current != null && current.lastScoredDay == today) {
    return current.scheduled(exercise, today + intervalDays(current.score));
  }
  final nextDay = today + (isFailed ? 1 : intervalDays(score));
  final progress = SenseProgress(
    senseId: senseId,
    score: score,
    fullStreak: isFull ? (current?.fullStreak ?? 0) + 1 : 0,
    confirmations: isFailed || score != before
        ? 0
        : isFull && before == ceiling
        ? confirmations + 1
        : confirmations,
    dueDay: current?.dueDay ?? today,
    dueDays: {
      for (final MapEntry(key: other, value: day)
          in (current?.dueDays ?? const <ExerciseType, int>{}).entries)
        other: isFailed ? min(day, nextDay) : day,
      exercise: nextDay,
    },
    lastScoredDay: today,
  );
  final isConfirmed =
      progress.score > goal.score ||
      progress.confirmations >= goal.extraRepetitions;
  final isLearned =
      isFull &&
      ((current?.isLearned ?? false) ||
          reachesGoal(progress, goal) && isConfirmed);
  return isLearned
      ? progress.learnedSince(current?.learnedAt ?? now)
      : progress;
}

PracticeUpdate forgetSense(
  SenseProgress? current, {
  required String senseId,
  required DateTime now,
}) => (
  progress: SenseProgress(
    senseId: senseId,
    score: 0,
    fullStreak: 0,
    dueDay: practiceDay(now),
    lastScoredDay: current?.lastScoredDay,
  ),
  event: ReviewEvent(
    senseId: senseId,
    createdAt: now,
    result: ReviewResult.forgotten,
    scoreBefore: current?.score ?? 0,
    scoreAfter: 0,
  ),
);

bool isCheckDue(
  SenseProgress progress, {
  required int? checkLearnedDays,
  required int today,
}) =>
    progress.isLearned &&
    checkLearnedDays != null &&
    progress.lastScoredDay != null &&
    progress.lastScoredDay! + checkLearnedDays <= today;
