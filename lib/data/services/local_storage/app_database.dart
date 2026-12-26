import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';

import '../../model/category_tables.dart';
import '../../model/context_tables.dart';
import '../../model/pipeline_tables.dart';
import '../../model/words_table.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Words,
    PipelineRuns,
    PipelineSteps,
    Categories,
    WordCategories,
    Contexts,
    WordContexts,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  AppDatabase.onDevice() : super(LazyDatabase(_openFile));

  @override
  int get schemaVersion => 8;

  static const _oldestKeptVersion = 7;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (migrator, from, to) => from < _oldestKeptVersion
        ? _recreate(migrator)
        : _addContexts(migrator),
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );

  Future<void> _addContexts(Migrator migrator) async {
    await migrator.createTable(contexts);
    await migrator.createTable(wordContexts);
  }

  Future<void> _recreate(Migrator migrator) async {
    final dependentsFirst = <TableInfo>[
      wordContexts,
      contexts,
      wordCategories,
      categories,
      pipelineSteps,
      pipelineRuns,
      words,
    ];
    for (final table in dependentsFirst) {
      await migrator.deleteTable(table.actualTableName);
    }
    await migrator.createAll();
  }

  static Future<QueryExecutor> _openFile() async {
    final directory = await getApplicationSupportDirectory();
    return NativeDatabase.createInBackground(
      File.fromUri(directory.uri.resolve('lexicon.sqlite')),
    );
  }
}
