import 'package:drift/drift.dart';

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
