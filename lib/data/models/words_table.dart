import 'package:drift/drift.dart';

@DataClassName('WordRow')
class Words extends Table {
  TextColumn get id => text()();
  TextColumn get enteredWord => text()();
  TextColumn get lemma => text().nullable()();
  TextColumn get lemmaKey => text().nullable()();
  TextColumn get enteredKey => text()();
  TextColumn get studiedLang => text()();
  TextColumn get nativeLang => text()();
  TextColumn get groupsJson => text().nullable()();
  TextColumn get variantsJson => text().nullable()();
  TextColumn get modelId => text()();
  IntColumn get createdAt => integer()();
  TextColumn get searchKey => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {studiedLang, lemmaKey},
  ];
}
