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
  BoolColumn get isLearning => boolean().withDefault(const Constant(false))();
  IntColumn get score => integer().withDefault(const Constant(0))();
  IntColumn get fullStreak => integer().withDefault(const Constant(0))();
  IntColumn get confirmations => integer().withDefault(const Constant(0))();
  IntColumn get dueDay => integer().nullable()();
  TextColumn get dueDaysJson => text().withDefault(const Constant('{}'))();
  IntColumn get lastScoredDay => integer().nullable()();
  IntColumn get learnedAt => integer().nullable()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {id};
}
