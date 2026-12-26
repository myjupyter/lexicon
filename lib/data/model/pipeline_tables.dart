import 'package:drift/drift.dart';

import 'words_table.dart';

@DataClassName('RunRow')
class PipelineRuns extends Table {
  TextColumn get id => text()();
  TextColumn get wordId =>
      text().references(Words, #id, onDelete: KeyAction.cascade)();
  TextColumn get type => text()();
  TextColumn get status => text()();
  TextColumn get errorCode => text().nullable()();
  TextColumn get suggestion => text().nullable()();
  IntColumn get createdAt => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('StepRow')
class PipelineSteps extends Table {
  TextColumn get runId =>
      text().references(PipelineRuns, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();
  TextColumn get kind => text()();
  TextColumn get argument => text().nullable()();
  TextColumn get status => text()();
  TextColumn get errorCode => text().nullable()();
  IntColumn get attempts => integer()();
  IntColumn get nextAttemptAt => integer().nullable()();

  @override
  Set<Column> get primaryKey => {runId, position};
}
