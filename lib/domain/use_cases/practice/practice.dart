import 'package:flutter/foundation.dart';

import 'package:lexicon/data/repositories/practice_repository.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/practice.dart';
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
  });

  final ExerciseType exercise;
  final int answered;
  final int size;
  final bool canStart;
  final bool canExtra;
  final bool canRepeat;

  Object get _fields =>
      (exercise, answered, size, canStart, canExtra, canRepeat);

  @override
  bool operator ==(Object other) =>
      other is ExerciseStatus && other._fields == _fields;

  @override
  int get hashCode => _fields.hashCode;

  @override
  String toString() => 'ExerciseStatus$_fields';
}

class Practice {
  Practice({required this._repository, this._now = DateTime.now});

  final PracticeRepository _repository;
  final DateTime Function() _now;

  Stream<List<ExerciseStatus>> watchStatuses(Language language) =>
      _repository.watchChanges().asyncMap(
        (_) async => [
          for (final exercise in ExerciseType.values)
            await status(exercise, language),
        ],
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
    );
  }

  Future<List<String>> compose(
    ExerciseType exercise,
    Language language,
    SessionKind kind,
  ) => _compose(exercise, language, kind);

  Future<void> answer(
    String wordId, {
    required ExerciseType exercise,
    required ReviewResult result,
    required PracticeMode mode,
  }) => _repository.update(
    wordId,
    exercise,
    (current) => scoreAnswer(
      current,
      wordId: wordId,
      exercise: exercise,
      result: result,
      mode: mode,
      now: _now(),
    ),
  );

  Future<void> forget(String wordId) async {
    for (final exercise in ExerciseType.values) {
      if (await _repository.progressOf(wordId, exercise) == null) continue;
      await _repository.update(
        wordId,
        exercise,
        (current) => forgetWord(current!, _now()),
      );
    }
  }

  Stream<bool> watchIsPractised(String wordId) =>
      _repository.watchIsPractised(wordId);

  Future<PracticeSettings> settings(ExerciseType exercise, Language language) =>
      _repository.settings(exercise, language);

  Future<void> saveSettings(PracticeSettings settings) =>
      _repository.saveSettings(settings);

  Future<int?> checkLearnedDays() => _repository.checkLearnedDays();

  Future<void> saveCheckLearnedDays(int? days) =>
      _repository.saveCheckLearnedDays(days);

  Future<List<String>> _compose(
    ExerciseType exercise,
    Language language,
    SessionKind kind,
  ) async {
    final settings = await _repository.settings(exercise, language);
    final candidates = await _repository.candidates(exercise, language);
    if (kind == SessionKind.repeat) {
      return composeRepeat(candidates, size: settings.batchSize);
    }
    return composePortion(
      candidates,
      size: settings.batchSize,
      today: practiceDay(_now()),
      checkLearnedDays: await _repository.checkLearnedDays(),
      answered: kind == SessionKind.today
          ? await _answeredToday(exercise, language)
          : const AnsweredCounts(),
    );
  }

  Future<AnsweredCounts> _answeredToday(
    ExerciseType exercise,
    Language language,
  ) {
    final now = _now();
    return _repository.answeredInPortion(
      exercise,
      language,
      from: DateTime(now.year, now.month, now.day),
      to: DateTime(now.year, now.month, now.day + 1),
    );
  }
}
