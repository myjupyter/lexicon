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
  TextColumn get filledBy => text().nullable()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();

  /// The lemma is known, so the id is stable across devices.
  BoolColumn get isReady => boolean().withDefault(const Constant(false))();
  TextColumn get searchKey => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {studiedLang, lemmaKey},
  ];
}
