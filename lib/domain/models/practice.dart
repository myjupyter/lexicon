import 'package:flutter/foundation.dart';

import 'package:lexicon/domain/models/language.dart';

enum ExerciseType {
  cards(ceiling: 6, penalty: 4),
  gaps(ceiling: 8, penalty: 2);

  const ExerciseType({required this.ceiling, required this.penalty});

  final int ceiling;
  final int penalty;
}

const maxExtraRepetitions = 3;
const typedAttempts = 3;

enum PracticeMode { portion, extra, repeat, secondLook }

enum ReviewResult {
  typed(2),
  accent(1),
  hinted(1),
  chosen(1, ceiling: 3),
  wrongChoice(0),
  revealed(0),
  forgotten(0),
  missed(0);

  const ReviewResult(this.points, {this.ceiling});

  final int points;
  final int? ceiling;
}

int practiceDay(DateTime time) =>
    DateTime.utc(time.year, time.month, time.day).millisecondsSinceEpoch ~/
    Duration.millisecondsPerDay;

@immutable
class SenseProgress {
  const SenseProgress({
    required this.senseId,
    required this.score,
    required this.fullStreak,
    required this.dueDay,
    this.confirmations = 0,
    this.dueDays = const {},
    this.lastScoredDay,
    this.learnedAt,
  });

  final String senseId;
  final int score;
  final int fullStreak;
  final int confirmations;
  final int dueDay;
  final Map<ExerciseType, int> dueDays;
  final int? lastScoredDay;
  final DateTime? learnedAt;

  bool get isLearned => learnedAt != null;

  int dueDayIn(ExerciseType exercise) => dueDays[exercise] ?? dueDay;

  SenseProgress forExercise(ExerciseType exercise) =>
      _copy(dueDay: dueDayIn(exercise), learnedAt: learnedAt);

  SenseProgress scheduled(ExerciseType exercise, int day) =>
      _copy(dueDays: {...dueDays, exercise: day}, learnedAt: learnedAt);

  SenseProgress learnedSince(DateTime? learnedAt) =>
      _copy(learnedAt: learnedAt);

  SenseProgress _copy({
    int? dueDay,
    Map<ExerciseType, int>? dueDays,
    required DateTime? learnedAt,
  }) => SenseProgress(
    senseId: senseId,
    score: score,
    fullStreak: fullStreak,
    confirmations: confirmations,
    dueDay: dueDay ?? this.dueDay,
    dueDays: dueDays ?? this.dueDays,
    lastScoredDay: lastScoredDay,
    learnedAt: learnedAt,
  );

  Object get _fields => (
    senseId,
    score,
    fullStreak,
    confirmations,
    dueDay,
    lastScoredDay,
    learnedAt,
  );

  @override
  bool operator ==(Object other) =>
      other is SenseProgress &&
      other._fields == _fields &&
      mapEquals(other.dueDays, dueDays);

  @override
  int get hashCode => _fields.hashCode;

  @override
  String toString() => 'SenseProgress$_fields';
}

@immutable
class ReviewEvent {
  const ReviewEvent({
    required this.senseId,
    required this.createdAt,
    required this.result,
    required this.scoreBefore,
    required this.scoreAfter,
    this.exercise,
    this.mode,
    this.isCheck = false,
  });

  final String senseId;
  final ExerciseType? exercise;
  final DateTime createdAt;
  final ReviewResult result;
  final int scoreBefore;
  final int scoreAfter;
  final PracticeMode? mode;
  final bool isCheck;

  Object get _fields => (
    senseId,
    exercise,
    createdAt,
    result,
    scoreBefore,
    scoreAfter,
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

typedef PracticeUpdate = ({SenseProgress? progress, ReviewEvent event});

typedef MarkedSense = ({String id, SenseProgress? progress});

typedef PractisedSense = ({SenseProgress progress, bool isMarked});

@immutable
class PracticeWord {
  const PracticeWord({
    required this.wordId,
    required this.createdAt,
    required this.marked,
  });

  final String wordId;
  final DateTime createdAt;
  final List<MarkedSense> marked;
}

@immutable
class LearningGoal {
  const LearningGoal({
    this.exercises = const {ExerciseType.cards, ExerciseType.gaps},
    this.extraRepetitions = 0,
  });

  final Set<ExerciseType> exercises;
  final int extraRepetitions;

  ExerciseType get lastExercise =>
      exercises.reduce((a, b) => a.ceiling >= b.ceiling ? a : b);

  int get score => lastExercise.ceiling;

  LearningGoal copyWith({
    Set<ExerciseType>? exercises,
    int? extraRepetitions,
  }) => LearningGoal(
    exercises: exercises ?? this.exercises,
    extraRepetitions: extraRepetitions ?? this.extraRepetitions,
  );

  @override
  bool operator ==(Object other) =>
      other is LearningGoal &&
      setEquals(other.exercises, exercises) &&
      other.extraRepetitions == extraRepetitions;

  @override
  int get hashCode =>
      Object.hash(Object.hashAllUnordered(exercises), extraRepetitions);

  @override
  String toString() => 'LearningGoal($exercises, $extraRepetitions)';
}

@immutable
class PracticeSettings {
  const PracticeSettings({
    required this.exercise,
    required this.language,
    this.batchSize = defaultBatchSize,
  });

  static const defaultBatchSize = 10;

  final ExerciseType exercise;
  final Language language;
  final int batchSize;

  PracticeSettings copyWith({int? batchSize}) => PracticeSettings(
    exercise: exercise,
    language: language,
    batchSize: batchSize ?? this.batchSize,
  );

  Object get _fields => (exercise, language, batchSize);

  @override
  bool operator ==(Object other) =>
      other is PracticeSettings && other._fields == _fields;

  @override
  int get hashCode => _fields.hashCode;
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
  final SenseProgress? progress;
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

@immutable
class PracticeReminder {
  const PracticeReminder({
    this.isEnabled = false,
    this.weekdays = everyDay,
    this.count = 1,
    this.fromMinutes = defaultFromMinutes,
    this.toMinutes = defaultToMinutes,
  });

  static const everyDay = {1, 2, 3, 4, 5, 6, 7};
  static const defaultFromMinutes = 19 * 60;
  static const defaultToMinutes = 21 * 60;
  static const maxCount = 4;

  final bool isEnabled;
  final Set<int> weekdays;
  final int count;
  final int fromMinutes;
  final int toMinutes;

  List<int> get times {
    if (count == 1) return [fromMinutes];
    final step = (toMinutes - fromMinutes) / (count - 1);
    return {
      for (var index = 0; index < count; index++)
        fromMinutes + (step * index).round(),
    }.toList();
  }

  PracticeReminder copyWith({
    bool? isEnabled,
    Set<int>? weekdays,
    int? count,
    int? fromMinutes,
    int? toMinutes,
  }) => PracticeReminder(
    isEnabled: isEnabled ?? this.isEnabled,
    weekdays: weekdays ?? this.weekdays,
    count: count ?? this.count,
    fromMinutes: fromMinutes ?? this.fromMinutes,
    toMinutes: toMinutes ?? this.toMinutes,
  );

  @override
  bool operator ==(Object other) =>
      other is PracticeReminder &&
      other.isEnabled == isEnabled &&
      setEquals(other.weekdays, weekdays) &&
      other.count == count &&
      other.fromMinutes == fromMinutes &&
      other.toMinutes == toMinutes;

  @override
  int get hashCode => Object.hash(
    isEnabled,
    Object.hashAllUnordered(weekdays),
    count,
    fromMinutes,
    toMinutes,
  );
}
