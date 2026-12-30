import 'package:drift/drift.dart';

import 'package:lexicon/data/models/words_table.dart';

@DataClassName('ContextRow')
class Contexts extends Table {
  TextColumn get id => text()();
  TextColumn get studiedLang => text()();
  TextColumn get nativeLang => text()();
  TextColumn get content => text().named('text')();
  TextColumn get translation => text().nullable()();
  IntColumn get createdAt => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('WordContextRow')
class WordContexts extends Table {
  TextColumn get id => text()();
  TextColumn get wordId =>
      text().references(Words, #id, onDelete: KeyAction.cascade)();
  TextColumn get contextId =>
      text().references(Contexts, #id, onDelete: KeyAction.cascade)();
  TextColumn get rangesJson => text()();
  IntColumn get groupIndex => integer().nullable()();
  IntColumn get senseIndex => integer().nullable()();
  BoolColumn get matched => boolean()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {wordId, contextId},
  ];
}
