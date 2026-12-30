import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'package:lexicon/domain/models/category.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/utils/lookup_key.dart';
import 'package:lexicon/data/services/local_storage/app_database.dart';

class CategoryNameTaken implements Exception {
  const CategoryNameTaken();
}

class CategoryRepository {
  const CategoryRepository(this._database);

  final AppDatabase _database;

  Stream<List<Category>> watchCategories(Language language) {
    final query = _database.select(_database.categories)
      ..where((categories) => categories.language.equals(language.code))
      ..orderBy([
        (categories) => OrderingTerm.asc(categories.createdAt),
        (categories) => OrderingTerm.asc(categories.rowId),
      ]);
    return query.watch().map((rows) => rows.map(_toCategory).toList());
  }

  Stream<CategoryAssignments> watchAssignments() =>
      _database.select(_database.wordCategories).watch().map((rows) {
        final assignments = <String, Set<String>>{};
        for (final row in rows) {
          (assignments[row.wordId] ??= {}).add(row.categoryId);
        }
        return assignments;
      });

  Future<Category> create({
    required Language language,
    required String name,
    String? icon,
  }) => _database.transaction(() async {
    final category = _normalized(const Uuid().v4(), name, icon);
    await _ensureNameIsFree(category, language.code);
    await _database
        .into(_database.categories)
        .insert(
          CategoryRow(
            id: category.id,
            name: category.name,
            language: language.code,
            nameKey: _nameKey(category),
            icon: category.icon,
            createdAt: DateTime.now().millisecondsSinceEpoch,
          ),
        );
    return category;
  });

  Future<Category> edit(String id, {required String name, String? icon}) =>
      _database.transaction(() async {
        final category = _normalized(id, name, icon);
        await _ensureNameIsFree(category, await _languageOf(id));
        await (_database.update(
          _database.categories,
        )..where((categories) => categories.id.equals(id))).write(
          CategoriesCompanion(
            name: Value(category.name),
            nameKey: Value(_nameKey(category)),
            icon: Value(category.icon),
          ),
        );
        return category;
      });

  Future<void> delete(String id) => (_database.delete(
    _database.categories,
  )..where((categories) => categories.id.equals(id))).go();

  Future<void> assign(String wordId, String categoryId) =>
      _database.transaction(() async {
        final word = await (_database.select(
          _database.words,
        )..where((words) => words.id.equals(wordId))).getSingle();
        if (await _languageOf(categoryId) != word.studiedLang) {
          throw ArgumentError.value(
            categoryId,
            'categoryId',
            'belongs to another language',
          );
        }
        await _database
            .into(_database.wordCategories)
            .insert(
              WordCategoryRow(wordId: wordId, categoryId: categoryId),
              mode: InsertMode.insertOrIgnore,
            );
      });

  Future<void> unassign(String wordId, String categoryId) =>
      (_database.delete(_database.wordCategories)..where(
            (assignments) =>
                assignments.wordId.equals(wordId) &
                assignments.categoryId.equals(categoryId),
          ))
          .go();

  Category _normalized(String id, String name, String? icon) {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      throw ArgumentError.value(name, 'name', 'is blank');
    }
    final trimmedIcon = icon?.trim() ?? '';
    return Category(
      id: id,
      name: trimmedName,
      icon: trimmedIcon.isEmpty ? null : trimmedIcon,
    );
  }

  String _nameKey(Category category) => lookupKey(category.name);

  Future<String> _languageOf(String categoryId) async {
    final query = _database.select(_database.categories)
      ..where((categories) => categories.id.equals(categoryId));
    return (await query.getSingle()).language;
  }

  Future<void> _ensureNameIsFree(Category category, String languageCode) async {
    final query = _database.select(_database.categories)
      ..where(
        (categories) =>
            categories.language.equals(languageCode) &
            categories.nameKey.equals(_nameKey(category)) &
            categories.id.equals(category.id).not(),
      );
    if (await query.getSingleOrNull() != null) throw const CategoryNameTaken();
  }

  Category _toCategory(CategoryRow row) =>
      Category(id: row.id, name: row.name, icon: row.icon);
}
