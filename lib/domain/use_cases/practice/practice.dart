import 'dart:math';

import 'package:flutter/foundation.dart';

import 'package:lexicon/data/repositories/practice_repository.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/practice.dart';
import 'package:lexicon/domain/models/word.dart';
import 'package:lexicon/domain/use_cases/practice/ladder.dart';
import 'package:lexicon/domain/use_cases/practice/sense_choice.dart';
import 'package:lexicon/domain/use_cases/practice/sense_selection.dart';
import 'package:lexicon/domain/use_cases/practice/portion.dart';
import 'package:lexicon/domain/use_cases/practice/scoring.dart';

enum SessionKind { today, extra, repeat }

@immutable
class ExerciseStatus {
  const ExerciseStatus({
    required this.exercise,
    required this.answered,
    required this.size,
    required this.canStart,
    required this.canExtra,
    required this.canRepeat,
    this.daysToNext,
  });

  final ExerciseType exercise;
  final int answered;
  final int size;
  final bool canStart;
  final bool canExtra;
  final bool canRepeat;
  final int? daysToNext;

  Object get _fields =>
      (exercise, answered, size, canStart, canExtra, canRepeat, daysToNext);

  @override
  bool operator ==(Object other) =>
      other is ExerciseStatus && other._fields == _fields;

  @override
  int get hashCode => _fields.hashCode;

  @override
  String toString() => 'ExerciseStatus$_fields';
}

class Practice {
  Practice({
    required this._repository,
    this._now = DateTime.now,
    Random? random,
  }) : _random = random ?? Random();

  final PracticeRepository _repository;
  final DateTime Function() _now;
  final Random _random;

  Stream<List<ExerciseStatus>> watchStatuses(Language language) =>
      _repository.watchChanges().asyncMap((_) async {
        final goal = await _repository.goal(language);
        return [
          for (final exercise in ExerciseType.values)
            if (goal.exercises.contains(exercise))
              await status(exercise, language),
        ];
      });

  Stream<Map<Language, LearningGoal>> watchGoals() =>
      _repository.watchChanges().asyncMap(
        (_) async => {
          for (final language in Language.studiable)
            language: await _repository.goal(language),
        },
      );

  Future<ExerciseStatus> status(
    ExerciseType exercise,
    Language language,
  ) async {
    final settings = await _repository.settings(exercise, language);
    final today = await _compose(exercise, language, SessionKind.today);
    final extra = await _compose(exercise, language, SessionKind.extra);
    final repeat = await _compose(exercise, language, SessionKind.repeat);
    final answered = await _answeredToday(exercise, language);
    return ExerciseStatus(
      exercise: exercise,
      answered: answered.words,
      size: settings.batchSize,
      canStart: today.isNotEmpty,
      canExtra: extra.isNotEmpty,
      canRepeat: repeat.isNotEmpty,
      daysToNext: today.isEmpty && extra.isEmpty
          ? await _daysToNext(exercise, language)
          : null,
    );
  }

  Future<List<String>> compose(
    ExerciseType exercise,
    Language language,
    SessionKind kind,
  ) => _compose(exercise, language, kind);

  Future<UsedSense?> senseOf(
    Word word,
    ExerciseType exercise,
    SessionKind kind,
  ) async {
    final senses = sensesOf(word);
    final today = practiceDay(_now());
    final answered = await _answeredSenses(exercise, word.studiedLanguage);
    final chosen = askedSense(
      _asked(
        [
          for (final (group: _, :sense) in senses)
            if (sense.isLearning) (id: sense.id, progress: sense.progress),
        ],
        exercise: exercise,
        goal: await _repository.goal(word.studiedLanguage),
        kind: kind,
        answered: answered,
      ),
      today: today,
      checkLearnedDays: await _repository.checkLearnedDays(),
      answered: answered,
      practisedOnly: kind == SessionKind.repeat,
    );
    return senses.where((used) => used.sense.id == chosen?.id).firstOrNull ??
        senses.firstOrNull;
  }

  Future<void> answer(
    String senseId, {
    required ExerciseType exercise,
    required ReviewResult result,
    required PracticeMode mode,
  }) async {
    final language = await _repository.languageOf(senseId);
    if (language == null) return;
    final goal = await _repository.goal(language);
    await _repository.update(
      senseId,
      (current) => scoreAnswer(
        current,
        senseId: senseId,
        exercise: exercise,
        result: result,
        mode: mode,
        goal: goal,
        now: _now(),
      ),
    );
  }

  Future<void> forget(String wordId) async {
    for (final sense in await _repository.markedSenses(wordId)) {
      await _repository.update(
        sense.id,
        (current) => forgetSense(current, senseId: sense.id, now: _now()),
      );
    }
  }

  Stream<bool> watchIsPractised(String wordId) =>
      _repository.watchIsPractised(wordId);

  Future<PracticeSettings> settings(ExerciseType exercise, Language language) =>
      _repository.settings(exercise, language);

  Future<void> saveSettings(PracticeSettings settings) =>
      _repository.saveSettings(settings);

  Future<LearningGoal> goal(Language language) => _repository.goal(language);

  Future<int> returningSenses(Language language, LearningGoal next) async => [
    for (final (:progress, :isMarked) in await _repository.practised(language))
      if (isMarked && progress.isLearned && !reachesGoal(progress, next))
        progress,
  ].length;

  Future<void> saveGoal(Language language, LearningGoal next) async {
    final current = await _repository.goal(language);
    if (next.score != current.score) await _relearn(language, next);
    await _repository.saveGoal(language, next);
  }

  Future<void> _relearn(Language language, LearningGoal goal) async {
    final now = _now();
    await _repository.saveLearned([
      for (final (:progress, isMarked: _) in await _repository.practised(
        language,
      ))
        if (progress.isLearned
            ? !reachesGoal(progress, goal)
            : meetsGoal(progress, goal))
          progress.learnedSince(progress.isLearned ? null : now),
    ], now: now);
  }

  Future<int?> checkLearnedDays() => _repository.checkLearnedDays();

  Future<void> saveCheckLearnedDays(int? days) =>
      _repository.saveCheckLearnedDays(days);

  Future<List<String>> _compose(
    ExerciseType exercise,
    Language language,
    SessionKind kind,
  ) async {
    final settings = await _repository.settings(exercise, language);
    final today = practiceDay(_now());
    final checkLearnedDays = await _repository.checkLearnedDays();
    final goal = await _repository.goal(language);
    final isRepeat = kind == SessionKind.repeat;
    final answered = await _answeredSenses(exercise, language);
    final candidates = <PracticeCandidate>[];
    for (final word in await _repository.words(language)) {
      final asked = _asked(
        word.marked,
        exercise: exercise,
        goal: goal,
        kind: kind,
        answered: answered,
      );
      if (asked.isEmpty) continue;
      candidates.add(
        PracticeCandidate(
          wordId: word.wordId,
          createdAt: word.createdAt,
          progress: askedSense(
            asked,
            today: today,
            checkLearnedDays: checkLearnedDays,
            answered: answered,
            practisedOnly: isRepeat,
          )?.progress,
        ),
      );
    }
    if (isRepeat) {
      return composeRepeat(
        candidates,
        size: settings.batchSize,
        random: _random,
      );
    }
    return composePortion(
      candidates,
      size: settings.batchSize,
      today: today,
      checkLearnedDays: checkLearnedDays,
      answered: kind == SessionKind.today
          ? await _answeredToday(exercise, language)
          : const AnsweredCounts(),
    );
  }

  List<MarkedSense> _asked(
    List<MarkedSense> marked, {
    required ExerciseType exercise,
    required LearningGoal goal,
    required SessionKind kind,
    required Set<String> answered,
  }) => [
    for (final (:id, :progress)
        in kind == SessionKind.repeat
            ? marked
            : takenSenses(
                marked,
                exercise: exercise,
                goal: goal,
                answered: answered,
              ))
      (id: id, progress: progress?.forExercise(exercise)),
  ];

  Future<int?> _daysToNext(ExerciseType exercise, Language language) async {
    final today = practiceDay(_now());
    final goal = await _repository.goal(language);
    final checkLearnedDays = await _repository.checkLearnedDays();
    int? daysTo(SenseProgress? progress) {
      if (progress == null) return 1;
      if (!progress.isLearned) {
        return max(1, progress.dueDayIn(exercise) - today);
      }
      final scored = progress.lastScoredDay;
      if (checkLearnedDays == null || scored == null) return null;
      return max(1, scored + checkLearnedDays - today);
    }

    final days = [
      for (final word in await _repository.words(language))
        for (final sense in takenSenses(
          word.marked,
          exercise: exercise,
          goal: goal,
        ))
          ?daysTo(sense.progress),
    ];
    return days.isEmpty ? null : days.reduce(min);
  }

  Future<bool> isScoredToday(String senseId) async =>
      (await _repository.progressOf(senseId))?.lastScoredDay ==
      practiceDay(_now());

  Future<AnsweredCounts> _answeredToday(
    ExerciseType exercise,
    Language language,
  ) {
    final (:from, :to) = _todayRange();
    return _repository.answeredInPortion(
      exercise,
      language,
      from: from,
      to: to,
    );
  }

  Future<Set<String>> _answeredSenses(
    ExerciseType exercise,
    Language language,
  ) {
    final (:from, :to) = _todayRange();
    return _repository.answeredSenses(exercise, language, from: from, to: to);
  }

  ({DateTime from, DateTime to}) _todayRange() {
    final now = _now();
    return (
      from: DateTime(now.year, now.month, now.day),
      to: DateTime(now.year, now.month, now.day + 1),
    );
  }
}
