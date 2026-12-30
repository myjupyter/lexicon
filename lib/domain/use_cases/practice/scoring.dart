import 'dart:math';

import 'package:lexicon/domain/models/practice.dart';

const maxHalfPoints = 10;
const _failurePenalty = 4;
const _fullAnswersToLearn = 2;
const _intervalDays = [1, 2, 4, 9, 21, 21];

int intervalDays(int halfPoints) => _intervalDays[halfPoints ~/ 2];

bool changesProgress(PracticeMode mode, ReviewResult result) => switch (mode) {
  PracticeMode.portion || PracticeMode.extra => true,
  PracticeMode.repeat => result.scoreHalves == 0,
  PracticeMode.secondLook => false,
};

PracticeUpdate scoreAnswer(
  WordProgress? current, {
  required String wordId,
  required ExerciseType exercise,
  required ReviewResult result,
  required PracticeMode mode,
  required DateTime now,
}) {
  final before = current?.halfPoints ?? 0;
  final progress = changesProgress(mode, result)
      ? _scored(current, wordId, exercise, result.scoreHalves, now)
      : null;
  return (
    progress: progress,
    event: ReviewEvent(
      wordId: wordId,
      exercise: exercise,
      createdAt: now,
      result: result,
      halfPointsBefore: before,
      halfPointsAfter: progress?.halfPoints ?? before,
      mode: mode,
      isCheck: current?.isLearned ?? false,
    ),
  );
}

WordProgress _scored(
  WordProgress? current,
  String wordId,
  ExerciseType exercise,
  int scoreHalves,
  DateTime now,
) {
  final change = scoreHalves == 0 ? -_failurePenalty : scoreHalves;
  final halfPoints = min(
    maxHalfPoints,
    max(0, (current?.halfPoints ?? 0) + change),
  );
  final isFull = scoreHalves == ReviewResult.typed.scoreHalves;
  final fullStreak = isFull ? (current?.fullStreak ?? 0) + 1 : 0;
  final isLearned =
      halfPoints == maxHalfPoints && fullStreak >= _fullAnswersToLearn;
  final today = practiceDay(now);
  return WordProgress(
    wordId: wordId,
    exercise: exercise,
    halfPoints: halfPoints,
    fullStreak: fullStreak,
    dueDay: today + intervalDays(halfPoints),
    lastScoredDay: today,
    learnedAt: isLearned ? current?.learnedAt ?? now : null,
  );
}

PracticeUpdate forgetWord(WordProgress current, DateTime now) => (
  progress: WordProgress(
    wordId: current.wordId,
    exercise: current.exercise,
    halfPoints: 0,
    fullStreak: 0,
    dueDay: practiceDay(now),
    lastScoredDay: current.lastScoredDay,
  ),
  event: ReviewEvent(
    wordId: current.wordId,
    exercise: current.exercise,
    createdAt: now,
    result: ReviewResult.forgotten,
    halfPointsBefore: current.halfPoints,
    halfPointsAfter: 0,
  ),
);

bool isCheckDue(
  WordProgress progress, {
  required int? checkLearnedDays,
  required int today,
}) =>
    progress.isLearned &&
    checkLearnedDays != null &&
    progress.lastScoredDay != null &&
    progress.lastScoredDay! + checkLearnedDays <= today;
