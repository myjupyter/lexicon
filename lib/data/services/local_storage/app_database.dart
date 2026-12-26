import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';

import '../../../domain/models/word.dart';
import '../../model/category_tables.dart';
import '../../model/pipeline_tables.dart';
import '../../model/words_table.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [Words, PipelineRuns, PipelineSteps, Categories, WordCategories],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  AppDatabase.onDevice() : super(LazyDatabase(_openFile));

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (migrator, from, to) async {
      if (from < 2) {
        await migrator.deleteTable(words.actualTableName);
        await migrator.createAll();
        return;
      }
      if (from < 3) await _targetRunsAtSubjects(migrator);
      if (from < 4) {
        await migrator.createTable(categories);
        await migrator.createTable(wordCategories);
      }
    },
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );

  Future<void> _targetRunsAtSubjects(Migrator migrator) => migrator.alterTable(
    TableMigration(
      pipelineRuns,
      newColumns: [pipelineRuns.subjectType, pipelineRuns.subjectId],
      columnTransformer: {
        pipelineRuns.subjectType: const Constant(wordSubjectType),
        pipelineRuns.subjectId: const CustomExpression<String>('word_id'),
      },
    ),
  );

  static Future<QueryExecutor> _openFile() async {
    final directory = await getApplicationSupportDirectory();
    return NativeDatabase.createInBackground(
      File.fromUri(directory.uri.resolve('lexicon.sqlite')),
    );
  }
}
