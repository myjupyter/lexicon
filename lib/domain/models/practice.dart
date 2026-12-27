import 'package:flutter/foundation.dart';

import 'language.dart';

enum ExerciseType { cards, gaps }

enum PracticeMode { portion, extra, repeat, secondLook }

enum ReviewResult {
  typed(2),
  accent(1),
  hinted(1),
  chosen(1),
  wrongChoice(0),
  revealed(0),
  forgotten(0);

  const ReviewResult(this.scoreHalves);

  final int scoreHalves;
}

int practiceDay(DateTime time) =>
    DateTime.utc(time.year, time.month, time.day).millisecondsSinceEpoch ~/
    Duration.millisecondsPerDay;

@immutable
class WordProgress {
  const WordProgress({
    required this.wordId,
    required this.exercise,
    required this.halfPoints,
    required this.fullStreak,
    required this.dueDay,
    this.lastScoredDay,
    this.learnedAt,
  });

  final String wordId;
  final ExerciseType exercise;
  final int halfPoints;
  final int fullStreak;
  final int dueDay;
  final int? lastScoredDay;
  final DateTime? learnedAt;

  bool get isLearned => learnedAt != null;

  Object get _fields => (
    wordId,
    exercise,
    halfPoints,
    fullStreak,
    dueDay,
    lastScoredDay,
    learnedAt,
  );

  @override
  bool operator ==(Object other) =>
      other is WordProgress && other._fields == _fields;

  @override
  int get hashCode => _fields.hashCode;

  @override
  String toString() => 'WordProgress$_fields';
}

@immutable
class ReviewEvent {
  const ReviewEvent({
    required this.wordId,
    required this.exercise,
    required this.createdAt,
    required this.result,
    required this.halfPointsBefore,
    required this.halfPointsAfter,
    this.mode,
    this.isCheck = false,
  });

  final String wordId;
  final ExerciseType exercise;
  final DateTime createdAt;
  final ReviewResult result;
  final int halfPointsBefore;
  final int halfPointsAfter;
  final PracticeMode? mode;
  final bool isCheck;

  Object get _fields => (
    wordId,
    exercise,
    createdAt,
    result,
    halfPointsBefore,
    halfPointsAfter,
    mode,
    isCheck,
  );

  @override
  bool operator ==(Object other) =>
      other is ReviewEvent && other._fields == _fields;

  @override
  int get hashCode => _fields.hashCode;

  @override
  String toString() => 'ReviewEvent$_fields';
}

typedef PracticeUpdate = ({WordProgress? progress, ReviewEvent event});

@immutable
class PracticeSchedule {
  const PracticeSchedule({
    required this.exercise,
    required this.language,
    this.weekdays = everyDay,
    this.batchSize = defaultBatchSize,
    this.reminderEnabled = false,
    this.reminderFromMinutes = defaultReminderFromMinutes,
    this.reminderToMinutes = defaultReminderToMinutes,
    this.reminderCount = 1,
    this.checkLearnedDays,
  });

  static const everyDay = {1, 2, 3, 4, 5, 6, 7};
  static const defaultBatchSize = 10;
  static const defaultReminderFromMinutes = 19 * 60;
  static const defaultReminderToMinutes = 21 * 60;
  static const maxReminderCount = 4;

  final ExerciseType exercise;
  final Language language;
  final Set<int> weekdays;
  final int batchSize;
  final bool reminderEnabled;
  final int reminderFromMinutes;
  final int reminderToMinutes;
  final int reminderCount;
  final int? checkLearnedDays;

  bool isPracticeDay(DateTime time) => weekdays.contains(time.weekday);

  List<int> get reminderTimes {
    if (reminderCount == 1) return [reminderFromMinutes];
    final step =
        (reminderToMinutes - reminderFromMinutes) / (reminderCount - 1);
    return {
      for (var index = 0; index < reminderCount; index++)
        reminderFromMinutes + (step * index).round(),
    }.toList();
  }

  PracticeSchedule copyWith({
    Set<int>? weekdays,
    int? batchSize,
    bool? reminderEnabled,
    int? reminderFromMinutes,
    int? reminderToMinutes,
    int? reminderCount,
    int? Function()? checkLearnedDays,
  }) => PracticeSchedule(
    exercise: exercise,
    language: language,
    weekdays: weekdays ?? this.weekdays,
    batchSize: batchSize ?? this.batchSize,
    reminderEnabled: reminderEnabled ?? this.reminderEnabled,
    reminderFromMinutes: reminderFromMinutes ?? this.reminderFromMinutes,
    reminderToMinutes: reminderToMinutes ?? this.reminderToMinutes,
    reminderCount: reminderCount ?? this.reminderCount,
    checkLearnedDays: checkLearnedDays == null
        ? this.checkLearnedDays
        : checkLearnedDays(),
  );

  @override
  bool operator ==(Object other) =>
      other is PracticeSchedule &&
      other.exercise == exercise &&
      other.language == language &&
      setEquals(other.weekdays, weekdays) &&
      other.batchSize == batchSize &&
      other.reminderEnabled == reminderEnabled &&
      other.reminderFromMinutes == reminderFromMinutes &&
      other.reminderToMinutes == reminderToMinutes &&
      other.reminderCount == reminderCount &&
      other.checkLearnedDays == checkLearnedDays;

  @override
  int get hashCode => Object.hash(
    exercise,
    language,
    Object.hashAllUnordered(weekdays),
    batchSize,
    reminderEnabled,
    reminderFromMinutes,
    reminderToMinutes,
    reminderCount,
    checkLearnedDays,
  );
}

@immutable
class PracticeCandidate {
  const PracticeCandidate({
    required this.wordId,
    required this.createdAt,
    this.progress,
  });

  final String wordId;
  final DateTime createdAt;
  final WordProgress? progress;
}

@immutable
class AnsweredCounts {
  const AnsweredCounts({this.words = 0, this.checks = 0});

  final int words;
  final int checks;

  @override
  bool operator ==(Object other) =>
      other is AnsweredCounts && other.words == words && other.checks == checks;

  @override
  int get hashCode => Object.hash(words, checks);

  @override
  String toString() => 'AnsweredCounts($words, $checks)';
}
