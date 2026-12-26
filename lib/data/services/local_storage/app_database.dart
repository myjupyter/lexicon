import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';

import '../../model/pipeline_tables.dart';
import '../../model/words_table.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [Words, PipelineRuns, PipelineSteps])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  AppDatabase.onDevice() : super(LazyDatabase(_openFile));

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (migrator, from, to) async {
      await migrator.deleteTable(words.actualTableName);
      await migrator.createAll();
    },
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );

  static Future<QueryExecutor> _openFile() async {
    final directory = await getApplicationSupportDirectory();
    return NativeDatabase.createInBackground(
      File.fromUri(directory.uri.resolve('lexicon.sqlite')),
    );
  }
}
