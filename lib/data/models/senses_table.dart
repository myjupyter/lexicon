import 'package:drift/drift.dart';

import 'package:lexicon/data/models/words_table.dart';

@DataClassName('SenseRow')
class Senses extends Table {
  TextColumn get id => text()();
  TextColumn get wordId =>
      text().references(Words, #id, onDelete: KeyAction.cascade)();
  TextColumn get groupId => text()();
  TextColumn get partOfSpeech => text()();
  IntColumn get position => integer()();
  TextColumn get translationsJson => text()();
  TextColumn get meaning => text()();
  TextColumn get grammar => text()();
  TextColumn get examplesJson => text()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {id};
}
