import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../domain/models/language.dart';
import '../../domain/models/pipeline.dart';
import '../../domain/models/practice.dart';
import '../../domain/models/word.dart';
import '../services/local_storage/app_database.dart';

class PracticeRepository {
  PracticeRepository(this._database);

  final AppDatabase _database;
  final _scheduleChanges = StreamController<void>.broadcast();

  Stream<void> get scheduleChanges => _scheduleChanges.stream;

  Stream<void> watchChanges() => Stream.multi((controller) {
    controller.add(null);
    final subscription = _database
        .tableUpdates(
          TableUpdateQuery.onAllTables([
            _database.words,
            _database.pipelineRuns,
            _database.wordProgressEntries,
            _database.reviewEvents,
            _database.practiceSchedules,
          ]),
        )
        .listen((_) => controller.add(null));
    controller.onCancel = subscription.cancel;
  });

  Future<PracticeSchedule> schedule(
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
    return row == null
        ? PracticeSchedule(exercise: exercise, language: language)
        : _toSchedule(row);
  }

  Future<List<PracticeSchedule>> savedSchedules() async => [
    for (final row in await _database.select(_database.practiceSchedules).get())
      _toSchedule(row),
  ];

  Future<void> saveSchedule(PracticeSchedule schedule) async {
    await _database
        .into(_database.practiceSchedules)
        .insertOnConflictUpdate(
          PracticeScheduleRow(
            exerciseType: schedule.exercise.name,
            studiedLang: schedule.language.code,
            weekdays: _weekdayMask(schedule.weekdays),
            batchSize: schedule.batchSize,
            reminderEnabled: schedule.reminderEnabled,
            reminderFromMinutes: schedule.reminderFromMinutes,
            reminderToMinutes: schedule.reminderToMinutes,
            reminderCount: schedule.reminderCount,
            checkLearnedDays: schedule.checkLearnedDays,
          ),
        );
    _scheduleChanges.add(null);
  }

  Future<List<PracticeCandidate>> candidates(
    ExerciseType exercise,
    Language language,
  ) async {
    final words = _database.words;
    final runs = _database.pipelineRuns;
    final progress = _database.wordProgressEntries;
    final query =
        _database.select(words).join([
            leftOuterJoin(
              runs,
              runs.subjectId.equalsExp(words.id) &
                  runs.subjectType.equals(wordSubjectType) &
                  runs.type.equals(enrichPipeline),
            ),
            leftOuterJoin(
              progress,
              progress.wordId.equalsExp(words.id) &
                  progress.exerciseType.equals(exercise.name),
            ),
          ])
          ..where(words.studiedLang.equals(language.code))
          ..orderBy([
            OrderingTerm.asc(words.createdAt),
            OrderingTerm.asc(words.rowId),
          ]);
    return [
      for (final row in await query.get())
        if (_hasFinishedCard(row.readTable(words), row.readTableOrNull(runs)))
          PracticeCandidate(
            wordId: row.readTable(words).id,
            createdAt: DateTime.fromMillisecondsSinceEpoch(
              row.readTable(words).createdAt,
            ),
            progress: switch (row.readTableOrNull(progress)) {
              final saved? => _toProgress(saved),
              null => null,
            },
          ),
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
    final query =
        _database.select(events).join([
          innerJoin(words, words.id.equalsExp(events.wordId)),
        ])..where(
          words.studiedLang.equals(language.code) &
              events.exerciseType.equals(exercise.name) &
              events.mode.equals(PracticeMode.portion.name) &
              events.createdAt.isBiggerOrEqualValue(
                from.millisecondsSinceEpoch,
              ) &
              events.createdAt.isSmallerThanValue(to.millisecondsSinceEpoch),
        );
    final rows = [for (final row in await query.get()) row.readTable(events)];
    return AnsweredCounts(
      words: {for (final row in rows) row.wordId}.length,
      checks: {
        for (final row in rows)
          if (row.isCheck) row.wordId,
      }.length,
    );
  }

  Future<WordProgress?> progressOf(String wordId, ExerciseType exercise) async {
    final query = _database.select(_database.wordProgressEntries)
      ..where(
        (progress) =>
            progress.wordId.equals(wordId) &
            progress.exerciseType.equals(exercise.name),
      );
    final row = await query.getSingleOrNull();
    return row == null ? null : _toProgress(row);
  }

  Stream<bool> watchIsPractised(String wordId) {
    final query = _database.select(_database.wordProgressEntries)
      ..where((progress) => progress.wordId.equals(wordId));
    return query.watch().map((rows) => rows.isNotEmpty).distinct();
  }

  Future<List<ReviewEvent>> history(String wordId) async {
    final query = _database.select(_database.reviewEvents)
      ..where((events) => events.wordId.equals(wordId))
      ..orderBy([
        (events) => OrderingTerm.asc(events.createdAt),
        (events) => OrderingTerm.asc(events.rowId),
      ]);
    return [for (final row in await query.get()) _toEvent(row)];
  }

  Future<void> update(
    String wordId,
    ExerciseType exercise,
    PracticeUpdate Function(WordProgress? current) change,
  ) => _database.transaction(() async {
    final word = await (_database.select(
      _database.words,
    )..where((words) => words.id.equals(wordId))).getSingleOrNull();
    if (word == null) return;
    final (:progress, :event) = change(await progressOf(wordId, exercise));
    if (progress != null) {
      await _database
          .into(_database.wordProgressEntries)
          .insertOnConflictUpdate(_toProgressRow(progress));
    }
    await _database.into(_database.reviewEvents).insert(_toEventRow(event));
  });

  bool _hasFinishedCard(WordRow word, RunRow? run) {
    final isDone = run == null || run.status == PipelineStatus.done.name;
    final groups = jsonDecode(word.groupsJson ?? '[]') as List<dynamic>;
    return isDone &&
        groups.any(
          (group) =>
              ((group as Map<String, dynamic>)['senses'] as List?)
                  ?.isNotEmpty ??
              false,
        );
  }

  int _weekdayMask(Set<int> weekdays) =>
      weekdays.fold(0, (mask, day) => mask | 1 << (day - 1));

  PracticeSchedule _toSchedule(PracticeScheduleRow row) => PracticeSchedule(
    exercise: ExerciseType.values.byName(row.exerciseType),
    language: Language.fromCode(row.studiedLang),
    weekdays: {
      for (var day = 1; day <= 7; day++)
        if (row.weekdays & 1 << (day - 1) != 0) day,
    },
    batchSize: row.batchSize,
    reminderEnabled: row.reminderEnabled,
    reminderFromMinutes: row.reminderFromMinutes,
    reminderToMinutes: row.reminderToMinutes,
    reminderCount: row.reminderCount,
    checkLearnedDays: row.checkLearnedDays,
  );

  WordProgress _toProgress(WordProgressRow row) => WordProgress(
    wordId: row.wordId,
    exercise: ExerciseType.values.byName(row.exerciseType),
    halfPoints: row.halfPoints,
    fullStreak: row.fullStreak,
    dueDay: row.dueDay,
    lastScoredDay: row.lastScoredDay,
    learnedAt: switch (row.learnedAt) {
      final millis? => DateTime.fromMillisecondsSinceEpoch(millis),
      null => null,
    },
  );

  WordProgressRow _toProgressRow(WordProgress progress) => WordProgressRow(
    wordId: progress.wordId,
    exerciseType: progress.exercise.name,
    halfPoints: progress.halfPoints,
    fullStreak: progress.fullStreak,
    dueDay: progress.dueDay,
    lastScoredDay: progress.lastScoredDay,
    learnedAt: progress.learnedAt?.millisecondsSinceEpoch,
  );

  ReviewEvent _toEvent(ReviewEventRow row) => ReviewEvent(
    wordId: row.wordId,
    exercise: ExerciseType.values.byName(row.exerciseType),
    createdAt: DateTime.fromMillisecondsSinceEpoch(row.createdAt),
    result: ReviewResult.values.byName(row.result),
    halfPointsBefore: row.halfPointsBefore,
    halfPointsAfter: row.halfPointsAfter,
    mode: switch (row.mode) {
      final name? => PracticeMode.values.byName(name),
      null => null,
    },
    isCheck: row.isCheck,
  );

  ReviewEventRow _toEventRow(ReviewEvent event) => ReviewEventRow(
    id: const Uuid().v4(),
    wordId: event.wordId,
    exerciseType: event.exercise.name,
    createdAt: event.createdAt.millisecondsSinceEpoch,
    result: event.result.name,
    scoreHalves: event.result.scoreHalves,
    halfPointsBefore: event.halfPointsBefore,
    halfPointsAfter: event.halfPointsAfter,
    mode: event.mode?.name,
    isCheck: event.isCheck,
  );
}
