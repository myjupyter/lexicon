import 'package:drift/drift.dart';

import 'package:lexicon/data/models/senses_table.dart';

@DataClassName('ReviewEventRow')
class ReviewEvents extends Table {
  TextColumn get id => text()();
  TextColumn get senseId =>
      text().references(Senses, #id, onDelete: KeyAction.cascade)();
  TextColumn get exerciseType => text().nullable()();
  IntColumn get createdAt => integer()();
  TextColumn get result => text()();
  IntColumn get points => integer()();
  IntColumn get scoreBefore => integer()();
  IntColumn get scoreAfter => integer()();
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
