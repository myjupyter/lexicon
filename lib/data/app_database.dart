import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

@DataClassName('WordRow')
class Words extends Table {
  TextColumn get id => text()();
  TextColumn get enteredWord => text()();
  TextColumn get lemma => text()();
  TextColumn get lemmaKey => text().unique()();
  TextColumn get transcription => text()();
  TextColumn get studiedLang => text()();
  TextColumn get nativeLang => text()();
  TextColumn get sensesJson => text()();
  TextColumn get modelId => text()();
  IntColumn get createdAt => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [Words])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  AppDatabase.onDevice() : super(LazyDatabase(_openFile));

  @override
  int get schemaVersion => 1;

  static Future<QueryExecutor> _openFile() async {
    final directory = await getApplicationSupportDirectory();
    return NativeDatabase.createInBackground(
      File.fromUri(directory.uri.resolve('lexicon.sqlite')),
    );
  }
}
