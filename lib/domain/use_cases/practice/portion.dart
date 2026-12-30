import 'dart:math';

import 'package:lexicon/domain/models/practice.dart';
import 'package:lexicon/domain/use_cases/practice/scoring.dart';

int checkLimit(int size) => max(1, size * 3 ~/ 10);

bool needsSecondLook(ReviewResult result, PracticeMode mode) =>
    result.scoreHalves == 0 && mode != PracticeMode.secondLook;

List<String> composePortion(
  List<PracticeCandidate> candidates, {
  required int size,
  required int today,
  required int? checkLearnedDays,
  AnsweredCounts answered = const AnsweredCounts(),
}) {
  final slots = max(0, size - answered.words);
  final checkSlots = max(0, checkLimit(size) - answered.checks);
  final learning = candidates.where((candidate) {
    final progress = candidate.progress;
    return progress != null && !progress.isLearned && progress.dueDay <= today;
  }).toList()..sort(_mostOverdueFirst);
  final fresh =
      candidates.where((candidate) => candidate.progress == null).toList()
        ..sort(_oldestFirst);
  final checks = candidates.where((candidate) {
    final progress = candidate.progress;
    return progress != null &&
        isCheckDue(progress, checkLearnedDays: checkLearnedDays, today: today);
  }).toList()..sort(_longestUncheckedFirst);
  return [
    for (final candidate in [
      ...learning,
      ...fresh,
      ...checks.take(checkSlots),
    ].take(slots))
      candidate.wordId,
  ];
}

List<String> composeRepeat(
  List<PracticeCandidate> candidates, {
  required int size,
}) {
  final practised =
      candidates.where((candidate) => candidate.progress != null).toList()
        ..sort(_weakestFirst);
  return [for (final candidate in practised.take(size)) candidate.wordId];
}

int _oldestFirst(PracticeCandidate a, PracticeCandidate b) =>
    a.createdAt.compareTo(b.createdAt);

int _mostOverdueFirst(PracticeCandidate a, PracticeCandidate b) {
  final byDue = a.progress!.dueDay.compareTo(b.progress!.dueDay);
  return byDue != 0 ? byDue : _oldestFirst(a, b);
}

int _longestUncheckedFirst(PracticeCandidate a, PracticeCandidate b) {
  final byScored = a.progress!.lastScoredDay!.compareTo(
    b.progress!.lastScoredDay!,
  );
  return byScored != 0 ? byScored : _oldestFirst(a, b);
}

int _weakestFirst(PracticeCandidate a, PracticeCandidate b) {
  final byPoints = a.progress!.halfPoints.compareTo(b.progress!.halfPoints);
  return byPoints != 0 ? byPoints : _mostOverdueFirst(a, b);
}
