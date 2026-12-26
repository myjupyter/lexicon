import 'package:drift/drift.dart';

@DataClassName('RunRow')
class PipelineRuns extends Table {
  TextColumn get id => text()();
  TextColumn get subjectType => text()();
  TextColumn get subjectId => text()();
  TextColumn get type => text()();
  TextColumn get status => text()();
  TextColumn get errorCode => text().nullable()();
  TextColumn get suggestion => text().nullable()();
  TextColumn get lane => text().nullable()();
  IntColumn get createdAt => integer()();
  IntColumn get priority => integer()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {subjectType, subjectId, type},
  ];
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
