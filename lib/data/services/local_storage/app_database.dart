import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';

import 'package:lexicon/data/models/category_tables.dart';
import 'package:lexicon/data/models/context_tables.dart';
import 'package:lexicon/data/models/pipeline_tables.dart';
import 'package:lexicon/data/models/practice_tables.dart';
import 'package:lexicon/data/models/senses_table.dart';
import 'package:lexicon/data/models/words_table.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Words,
    Senses,
    PipelineRuns,
    PipelineSteps,
    Categories,
    WordCategories,
    Contexts,
    WordContexts,
    WordProgressEntries,
    ReviewEvents,
    PracticeSchedules,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  AppDatabase.onDevice() : super(LazyDatabase(_openFile));

  @override
  int get schemaVersion => 13;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (migrator, from, to) => _recreate(migrator),
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );

  Future<void> _recreate(Migrator migrator) async {
    final dependentsFirst = <TableInfo<Table, dynamic>>[
      practiceSchedules,
      reviewEvents,
      wordProgressEntries,
      wordContexts,
      contexts,
      wordCategories,
      categories,
      pipelineSteps,
      pipelineRuns,
      senses,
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
