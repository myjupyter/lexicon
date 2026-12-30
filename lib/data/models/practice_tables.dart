import 'package:drift/drift.dart';

import 'package:lexicon/data/models/words_table.dart';

@DataClassName('WordProgressRow')
class WordProgressEntries extends Table {
  @override
  String get tableName => 'word_progress';

  TextColumn get wordId =>
      text().references(Words, #id, onDelete: KeyAction.cascade)();
  TextColumn get exerciseType => text()();
  IntColumn get halfPoints => integer()();
  IntColumn get fullStreak => integer()();
  IntColumn get dueDay => integer()();
  IntColumn get lastScoredDay => integer().nullable()();
  IntColumn get learnedAt => integer().nullable()();

  @override
  Set<Column> get primaryKey => {wordId, exerciseType};
}

@DataClassName('ReviewEventRow')
class ReviewEvents extends Table {
  TextColumn get id => text()();
  TextColumn get wordId =>
      text().references(Words, #id, onDelete: KeyAction.cascade)();
  TextColumn get exerciseType => text()();
  IntColumn get createdAt => integer()();
  TextColumn get result => text()();
  IntColumn get scoreHalves => integer()();
  IntColumn get halfPointsBefore => integer()();
  IntColumn get halfPointsAfter => integer()();
  TextColumn get mode => text().nullable()();
  BoolColumn get isCheck => boolean()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('PracticeScheduleRow')
class PracticeSchedules extends Table {
  TextColumn get exerciseType => text()();
  TextColumn get studiedLang => text()();
  IntColumn get weekdays => integer()();
  IntColumn get batchSize => integer()();
  BoolColumn get reminderEnabled => boolean()();
  IntColumn get reminderFromMinutes => integer().named('reminder_minutes')();
  IntColumn get reminderToMinutes =>
      integer().withDefault(const Constant(21 * 60))();
  IntColumn get reminderCount => integer().withDefault(const Constant(1))();
  IntColumn get checkLearnedDays => integer().nullable()();

  @override
  Set<Column> get primaryKey => {exerciseType, studiedLang};
}
