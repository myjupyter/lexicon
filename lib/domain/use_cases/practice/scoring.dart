import 'dart:math';

import 'package:lexicon/domain/models/practice.dart';

const maxScore = 10;
const _failurePenalty = 4;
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
  required DateTime now,
}) {
  final before = current?.score ?? 0;
  final progress = changesProgress(mode, result)
      ? _scored(current, senseId, result.points, now)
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

SenseProgress _scored(
  SenseProgress? current,
  String senseId,
  int points,
  DateTime now,
) {
  final change = points == 0 ? -_failurePenalty : points;
  final score = min(maxScore, max(0, (current?.score ?? 0) + change));
  final isFull = points == ReviewResult.typed.points;
  final fullStreak = isFull ? (current?.fullStreak ?? 0) + 1 : 0;
  final isLearned = score == maxScore && fullStreak >= _fullAnswersToLearn;
  final today = practiceDay(now);
  return SenseProgress(
    senseId: senseId,
    score: score,
    fullStreak: fullStreak,
    dueDay: today + intervalDays(score),
    lastScoredDay: today,
    learnedAt: isLearned ? current?.learnedAt ?? now : null,
  );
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
