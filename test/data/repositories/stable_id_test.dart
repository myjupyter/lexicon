import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/data/repositories/category_repository.dart';
import 'package:lexicon/data/repositories/pipeline_repository.dart';
import 'package:lexicon/data/repositories/word_repository.dart';
import 'package:lexicon/data/services/local_storage/app_database.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/pipeline.dart';
import 'package:lexicon/domain/models/word.dart';
import 'package:lexicon/utils/stable_id.dart';

void main() {
  late AppDatabase database;
  late WordRepository words;
  late CategoryRepository categories;
  late PipelineRepository pipeline;
  var now = DateTime(2026);

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    now = DateTime(2026);
    words = WordRepository(database, now: () => now);
    categories = CategoryRepository(database, now: () => now);
    pipeline = PipelineRepository(database);
  });

  Word word(String id, {String? lemma}) => Word(
    id: id,
    enteredWord: 'ran',
    lemma: lemma,
    studiedLanguage: Language.en,
    nativeLanguage: Language.ru,
    modelId: 'test-model',
    createdAt: DateTime(2026),
  );

  final runId = stableId('word', 'run', 'en');

  test('the id ignores case, spaces and the form of a letter', () {
    expect(
      stableId('word', '  Cafe\u0301   au lait', 'fr'),
      stableId('word', 'caf\u00e9 au lait', 'fr'),
    );
    expect(
      stableId('word', 'pain', 'en'),
      isNot(stableId('word', 'pain', 'fr')),
    );
  });

  test('a word gets its stable id once ready, keeping its links', () async {
    await words.insertWord(word('draft'));
    final food = await categories.create(language: Language.en, name: 'Food');
    await categories.assign('draft', food.id);
    await pipeline.insertRun(
      PipelineRun(
        id: 'run',
        subject: const Subject(wordSubjectType, 'draft'),
        type: enrichPipeline,
        createdAt: DateTime(2026),
      ),
      const [NewStep('classify')],
    );

    await words.updateWord(word('draft', lemma: 'run'));

    expect((await database.select(database.words).getSingle()).isReady, false);
    expect(words.currentId('draft'), 'draft');

    await words.markReady('draft');

    expect(words.currentId('draft'), runId);
    expect((await database.select(database.words).getSingle()).isReady, true);
    expect(await categories.watchAssignments().first, {
      runId: {food.id},
    });
    expect(
      (await pipeline.findRun('run'))!.subject,
      Subject(wordSubjectType, runId),
    );
  });

  test('a deleted ready word stays marked and can be added again', () async {
    await words.insertWord(word('a', lemma: 'run'));
    await words.markReady('a');
    now = DateTime(2026, 2);

    await words.delete(runId);

    final row = await database.select(database.words).getSingle();
    expect(row.deletedAt, now.millisecondsSinceEpoch);
    expect(row.updatedAt, now.millisecondsSinceEpoch);
    expect(await words.findWord(runId), isNull);
    expect(await words.findIdByInput('run', language: Language.en), isNull);
    expect(await words.watchCount(Language.en).first, 0);

    await words.insertWord(word('draft'));
    await words.updateWord(word('draft', lemma: 'run'));
    await words.markReady('draft');

    final revived = await database.select(database.words).getSingle();
    expect(revived.id, runId);
    expect(revived.deletedAt, isNull);
  });

  test('a deleted word without a lemma is removed', () async {
    await words.insertWord(word('draft'));

    await words.delete('draft');

    expect(await database.select(database.words).get(), isEmpty);
  });

  test('a renamed category gets a new id and marks the old one', () async {
    await words.insertWord(word('a', lemma: 'run'));
    await words.markReady('a');
    final food = await categories.create(language: Language.en, name: 'Food');
    await categories.assign(runId, food.id);

    final meals = await categories.edit(food.id, name: 'Meals');

    expect(meals.id, stableId('category', 'meals', 'en'));
    expect(categories.currentId(food.id), meals.id);
    expect(await categories.watchCategories(Language.en).first, [meals]);
    expect(await categories.watchAssignments().first, {
      runId: {meals.id},
    });
    final old = await (database.select(
      database.categories,
    )..where((row) => row.id.equals(food.id))).getSingle();
    expect(old.deletedAt, isNotNull);

    final back = await categories.edit(meals.id, name: 'Food');

    expect(back.id, food.id);
    expect(categories.currentId(meals.id), food.id);
    expect(await categories.watchCategories(Language.en).first, [back]);
  });

  test('a deleted category can be created again', () async {
    final food = await categories.create(language: Language.en, name: 'Food');
    await categories.delete(food.id);
    expect(await categories.watchCategories(Language.en).first, isEmpty);

    final again = await categories.create(language: Language.en, name: 'food');

    expect(again.id, food.id);
    expect(await categories.watchCategories(Language.en).first, [again]);
  });
}
