import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/pipeline.dart';
import 'package:lexicon/domain/models/practice.dart';
import 'package:lexicon/domain/models/word.dart';
import 'package:lexicon/data/repositories/sense_rows.dart';
import 'package:lexicon/data/services/local_storage/app_database.dart';

class PracticeRepository {
  PracticeRepository(this._database, this._preferences);

  static const _unusedWeekdays = 127;
  static const _checkLearnedEntry = 'practice_check_learned_days';
  static const _checkOff = 0;
  static const _exercisesEntry = 'practice_exercises_';
  static const _extraRepetitionsEntry = 'practice_extra_repetitions_';

  final AppDatabase _database;
  final SharedPreferencesAsync _preferences;
  final _preferenceChanges = StreamController<void>.broadcast();

  Stream<void> watchChanges() => Stream.multi((controller) {
    controller.add(null);
    final subscription = _database
        .tableUpdates(
          TableUpdateQuery.onAllTables([
            _database.words,
            _database.pipelineRuns,
            _database.senses,
            _database.reviewEvents,
            _database.practiceSchedules,
          ]),
        )
        .listen((_) => controller.add(null));
    final preferences = _preferenceChanges.stream.listen(controller.add);
    controller.onCancel = () async {
      await preferences.cancel();
      await subscription.cancel();
    };
  });

  Future<PracticeSettings> settings(
    ExerciseType exercise,
    Language language,
  ) async {
    final query = _database.select(_database.practiceSchedules)
      ..where(
        (schedules) =>
            schedules.exerciseType.equals(exercise.name) &
            schedules.studiedLang.equals(language.code),
      );
    final row = await query.getSingleOrNull();
    return PracticeSettings(
      exercise: exercise,
      language: language,
      batchSize: row?.batchSize ?? PracticeSettings.defaultBatchSize,
    );
  }

  Future<void> saveSettings(PracticeSettings settings) => _database
      .into(_database.practiceSchedules)
      .insertOnConflictUpdate(
        PracticeScheduleRow(
          exerciseType: settings.exercise.name,
          studiedLang: settings.language.code,
          weekdays: _unusedWeekdays,
          batchSize: settings.batchSize,
          reminderEnabled: false,
          reminderFromMinutes: PracticeReminder.defaultFromMinutes,
          reminderToMinutes: PracticeReminder.defaultToMinutes,
          reminderCount: 1,
        ),
      );

  Future<LearningGoal> goal(Language language) async {
    final names = await _preferences.getStringList(
      '$_exercisesEntry${language.code}',
    );
    final extraRepetitions = await _preferences.getInt(
      '$_extraRepetitionsEntry${language.code}',
    );
    const fallback = LearningGoal();
    return fallback.copyWith(
      exercises: names == null
          ? null
          : {for (final name in names) ExerciseType.values.byName(name)},
      extraRepetitions: extraRepetitions,
    );
  }

  Future<void> saveGoal(Language language, LearningGoal goal) async {
    await _preferences.setStringList('$_exercisesEntry${language.code}', [
      for (final exercise in goal.exercises) exercise.name,
    ]);
    await _preferences.setInt(
      '$_extraRepetitionsEntry${language.code}',
      goal.extraRepetitions,
    );
    _preferenceChanges.add(null);
  }

  Future<int?> checkLearnedDays() async {
    final saved = await _preferences.getInt(_checkLearnedEntry);
    if (saved != null) return saved == _checkOff ? null : saved;
    final carried = await _carriedOverCheckDays();
    await saveCheckLearnedDays(carried);
    return carried;
  }

  Future<void> saveCheckLearnedDays(int? days) async {
    await _preferences.setInt(_checkLearnedEntry, days ?? _checkOff);
    _preferenceChanges.add(null);
  }

  Future<int?> _carriedOverCheckDays() async {
    final rows = await _database.select(_database.practiceSchedules).get();
    final chosen = [for (final row in rows) ?row.checkLearnedDays]..sort();
    return chosen.firstOrNull;
  }

  Future<List<PracticeWord>> words(Language language) async {
    final words = _database.words;
    final runs = _database.pipelineRuns;
    final senses = _database.senses;
    final query =
        _database.select(words).join([
            innerJoin(
              senses,
              senses.wordId.equalsExp(words.id) & senses.isLearning,
            ),
            leftOuterJoin(
              runs,
              runs.subjectId.equalsExp(words.id) &
                  runs.subjectType.equals(wordSubjectType) &
                  runs.type.equals(enrichPipeline),
            ),
          ])
          ..where(
            words.studiedLang.equals(language.code) & words.deletedAt.isNull(),
          )
          ..orderBy([
            OrderingTerm.asc(words.createdAt),
            OrderingTerm.asc(words.rowId),
            OrderingTerm.asc(senses.position),
          ]);
    final found = <String, PracticeWord>{};
    for (final row in await query.get()) {
      if (!_isDone(row.readTableOrNull(runs))) continue;
      final word = row.readTable(words);
      final sense = row.readTable(senses);
      found
          .putIfAbsent(
            word.id,
            () => PracticeWord(
              wordId: word.id,
              createdAt: DateTime.fromMillisecondsSinceEpoch(word.createdAt),
              marked: [],
            ),
          )
          .marked
          .add((id: sense.id, progress: toProgress(sense)));
    }
    return found.values.toList();
  }

  Future<List<MarkedSense>> markedSenses(String wordId) async {
    final query = _database.select(_database.senses)
      ..where((senses) => senses.wordId.equals(wordId) & senses.isLearning);
    return [
      for (final row in await query.get())
        (id: row.id, progress: toProgress(row)),
    ];
  }

  Future<AnsweredCounts> answeredInPortion(
    ExerciseType exercise,
    Language language, {
    required DateTime from,
    required DateTime to,
  }) async {
    final events = _database.reviewEvents;
    final words = _database.words;
    final query = _answers(exercise, language, from: from, to: to)
      ..where(events.mode.equals(PracticeMode.portion.name));
    final rows = await query.get();
    return AnsweredCounts(
      words: {for (final row in rows) row.readTable(words).id}.length,
      checks: {
        for (final row in rows)
          if (row.readTable(events).isCheck) row.readTable(words).id,
      }.length,
    );
  }

  Future<Set<String>> answeredSenses(
    ExerciseType exercise,
    Language language, {
    required DateTime from,
    required DateTime to,
  }) async {
    final events = _database.reviewEvents;
    final query = _answers(exercise, language, from: from, to: to)
      ..where(
        events.mode.isIn([PracticeMode.portion.name, PracticeMode.extra.name]),
      );
    return {for (final row in await query.get()) row.readTable(events).senseId};
  }

  JoinedSelectStatement<HasResultSet, dynamic> _answers(
    ExerciseType exercise,
    Language language, {
    required DateTime from,
    required DateTime to,
  }) {
    final events = _database.reviewEvents;
    final senses = _database.senses;
    final words = _database.words;
    return _database.select(events).join([
      innerJoin(senses, senses.id.equalsExp(events.senseId)),
      innerJoin(words, words.id.equalsExp(senses.wordId)),
    ])..where(
      words.studiedLang.equals(language.code) &
          events.exerciseType.equals(exercise.name) &
          events.createdAt.isBiggerOrEqualValue(from.millisecondsSinceEpoch) &
          events.createdAt.isSmallerThanValue(to.millisecondsSinceEpoch),
    );
  }

  Future<List<PractisedSense>> practised(Language language) async {
    final senses = _database.senses;
    final words = _database.words;
    final query =
        _database.select(senses).join([
          innerJoin(words, words.id.equalsExp(senses.wordId)),
        ])..where(
          words.studiedLang.equals(language.code) &
              words.deletedAt.isNull() &
              senses.dueDay.isNotNull(),
        );
    return [
      for (final row in await query.get())
        (
          progress: toProgress(row.readTable(senses))!,
          isMarked: row.readTable(senses).isLearning,
        ),
    ];
  }

  Future<void> saveLearned(
    List<SenseProgress> changed, {
    required DateTime now,
  }) => _database.transaction(() async {
    for (final progress in changed) {
      final sense = await _sense(progress.senseId);
      if (sense != null) await _saveProgress(progress, sense.wordId, now);
    }
  });

  Future<Language?> languageOf(String senseId) async {
    final senses = _database.senses;
    final words = _database.words;
    final query = _database.select(senses).join([
      innerJoin(words, words.id.equalsExp(senses.wordId)),
    ])..where(senses.id.equals(senseId));
    final row = await query.getSingleOrNull();
    return row == null
        ? null
        : Language.fromCode(row.readTable(words).studiedLang);
  }

  Future<SenseProgress?> progressOf(String senseId) async {
    final row = await _sense(senseId);
    return row == null ? null : toProgress(row);
  }

  Stream<bool> watchIsPractised(String wordId) {
    final query = _database.select(_database.senses)
      ..where(
        (senses) => senses.wordId.equals(wordId) & senses.dueDay.isNotNull(),
      );
    return query.watch().map((rows) => rows.isNotEmpty).distinct();
  }

  Future<List<ReviewEvent>> history(String wordId) async {
    final events = _database.reviewEvents;
    final senses = _database.senses;
    final query =
        _database.select(events).join([
            innerJoin(senses, senses.id.equalsExp(events.senseId)),
          ])
          ..where(senses.wordId.equals(wordId))
          ..orderBy([
            OrderingTerm.asc(events.createdAt),
            OrderingTerm.asc(events.rowId),
          ]);
    return [
      for (final row in await query.get()) _toEvent(row.readTable(events)),
    ];
  }

  Future<void> update(
    String senseId,
    PracticeUpdate Function(SenseProgress? current) change,
  ) => _database.transaction(() async {
    final sense = await _sense(senseId);
    if (sense == null) return;
    final word =
        await (_database.select(_database.words)..where(
              (words) =>
                  words.id.equals(sense.wordId) & words.deletedAt.isNull(),
            ))
            .getSingleOrNull();
    if (word == null) return;
    final (:progress, :event) = change(toProgress(sense));
    if (progress != null) {
      await _saveProgress(progress, word.id, event.createdAt);
    }
    await _database.into(_database.reviewEvents).insert(_toEventRow(event));
  });

  Future<SenseRow?> _sense(String senseId) => (_database.select(
    _database.senses,
  )..where((senses) => senses.id.equals(senseId))).getSingleOrNull();

  Future<void> _saveProgress(
    SenseProgress progress,
    String wordId,
    DateTime savedAt,
  ) async {
    final now = savedAt.millisecondsSinceEpoch;
    await (_database.update(
      _database.senses,
    )..where((senses) => senses.id.equals(progress.senseId))).write(
      SensesCompanion(
        score: Value(progress.score),
        fullStreak: Value(progress.fullStreak),
        confirmations: Value(progress.confirmations),
        dueDay: Value(progress.dueDay),
        dueDaysJson: Value(
          jsonEncode({
            for (final MapEntry(:key, :value) in progress.dueDays.entries)
              key.name: value,
          }),
        ),
        lastScoredDay: Value(progress.lastScoredDay),
        learnedAt: Value(progress.learnedAt?.millisecondsSinceEpoch),
        updatedAt: Value(now),
      ),
    );
    await (_database.update(_database.words)
          ..where((words) => words.id.equals(wordId)))
        .write(WordsCompanion(updatedAt: Value(now)));
  }

  bool _isDone(RunRow? run) =>
      run == null || run.status == PipelineStatus.done.name;

  ReviewEvent _toEvent(ReviewEventRow row) => ReviewEvent(
    senseId: row.senseId,
    exercise: switch (row.exerciseType) {
      final name? => ExerciseType.values.byName(name),
      null => null,
    },
    createdAt: DateTime.fromMillisecondsSinceEpoch(row.createdAt),
    result: ReviewResult.values.byName(row.result),
    scoreBefore: row.scoreBefore,
    scoreAfter: row.scoreAfter,
    mode: switch (row.mode) {
      final name? => PracticeMode.values.byName(name),
      null => null,
    },
    isCheck: row.isCheck,
  );

  ReviewEventRow _toEventRow(ReviewEvent event) => ReviewEventRow(
    id: const Uuid().v4(),
    senseId: event.senseId,
    exerciseType: event.exercise?.name,
    createdAt: event.createdAt.millisecondsSinceEpoch,
    result: event.result.name,
    points: event.result.points,
    scoreBefore: event.scoreBefore,
    scoreAfter: event.scoreAfter,
    mode: event.mode?.name,
    isCheck: event.isCheck,
  );
}
