import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/data/repositories/category_repository.dart';
import 'package:lexicon/data/repositories/word_repository.dart';
import 'package:lexicon/data/services/local_storage/app_database.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/pipeline.dart';
import 'package:lexicon/domain/models/word.dart';

import '../../../testing/sample_words.dart';

void main() {
  late WordRepository words;
  late CategoryRepository categories;

  setUp(() async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    words = WordRepository(database);
    categories = CategoryRepository(database);
    for (var index = 0; index < 5; index++) {
      await words.insertWord(
        unfilledWord(
          runState(PipelineStatus.pending),
          id: '$index',
          enteredWord: 'word-$index',
        ).word,
      );
    }
  });

  List<String> ids(List<SavedWord> saved) => [
    for (final entry in saved) entry.word.id,
  ];

  test('cursors split words of the same moment into pages', () async {
    final first = await words.findPageEnd(language: Language.en, pageSize: 2);
    expect(
      ids(
        await words.watchNewestFirst(language: Language.en, until: first).first,
      ),
      ['4', '3'],
    );

    final second = await words.findPageEnd(
      language: Language.en,
      pageSize: 2,
      after: first,
    );
    expect(
      ids(
        await words
            .watchNewestFirst(language: Language.en, until: second)
            .first,
      ),
      ['4', '3', '2', '1'],
    );

    expect(
      await words.findPageEnd(
        language: Language.en,
        pageSize: 2,
        after: second,
      ),
      isNull,
    );
    expect(await words.watchCount(Language.en).first, 5);
  });

  test('pages hold only words of the chosen categories', () async {
    final food = await categories.create(language: Language.en, name: 'Food');
    final travel = await categories.create(
      language: Language.en,
      name: 'Travel',
    );
    for (final id in ['0', '2', '4']) {
      await categories.assign(id, food.id);
    }
    await categories.assign('4', travel.id);
    final categoryIds = {food.id, travel.id};

    final end = await words.findPageEnd(
      language: Language.en,
      pageSize: 2,
      categoryIds: categoryIds,
    );
    final pages = words.watchNewestFirst(
      language: Language.en,
      until: end,
      categoryIds: categoryIds,
    );
    final changes = expectLater(
      pages.map(ids),
      emitsInOrder([
        ['4', '2'],
        ['4', '3', '2'],
      ]),
    );
    await pumpEventQueue();
    await categories.assign('3', travel.id);

    await changes;
  });

  test('can keep only words that are in every chosen category', () async {
    final food = await categories.create(language: Language.en, name: 'Food');
    final travel = await categories.create(
      language: Language.en,
      name: 'Travel',
    );
    for (final id in ['0', '2', '4']) {
      await categories.assign(id, food.id);
    }
    await categories.assign('4', travel.id);
    await categories.assign('3', travel.id);
    final categoryIds = {food.id, travel.id};

    final matching = words.watchNewestFirst(
      language: Language.en,
      categoryIds: categoryIds,
      matchEvery: true,
    );
    final count = words.watchMatchingCount(
      language: Language.en,
      categoryIds: categoryIds,
      matchEvery: true,
    );

    expect(ids(await matching.first), ['4']);
    expect(await count.first, 1);
  });

  Future<void> insertTranslated(String id, Language language) =>
      words.insertWord(
        Word(
          id: id,
          enteredWord: 'ran',
          lemma: 'run-$id',
          studiedLanguage: language,
          nativeLanguage: Language.ru,
          groups: russianRun().word.groups,
          modelId: 'test-model',
          createdAt: DateTime(2020),
        ),
      );

  test('finds words by translation in the active language only', () async {
    await insertTranslated('english', Language.en);
    await insertTranslated('french', Language.fr);

    final found = words.watchNewestFirst(language: Language.en, query: ' БЕГ ');

    expect(ids(await found.first), ['english']);
    expect(
      await words.watchMatchingCount(language: Language.en, query: 'бег').first,
      1,
    );
    expect(
      await words
          .watchMatchingCount(language: Language.en, query: 'двигаться')
          .first,
      0,
    );
  });

  test('takes wildcard characters literally', () async {
    for (final query in ['%', '_']) {
      expect(
        await words
            .watchMatchingCount(language: Language.en, query: query)
            .first,
        0,
      );
    }
  });

  test('searches within the chosen categories', () async {
    final food = await categories.create(language: Language.en, name: 'Food');
    await categories.assign('1', food.id);

    final found = words.watchNewestFirst(
      language: Language.en,
      categoryIds: {food.id},
      query: 'word',
    );

    expect(ids(await found.first), ['1']);
  });

  test('pages hold only matching words', () async {
    await insertTranslated('old', Language.en);
    await insertTranslated('older', Language.en);

    final first = await words.findPageEnd(
      language: Language.en,
      pageSize: 1,
      query: 'бежать',
    );
    final second = await words.findPageEnd(
      language: Language.en,
      pageSize: 1,
      after: first,
      query: 'бежать',
    );
    final found = words.watchNewestFirst(
      language: Language.en,
      until: second,
      query: 'бежать',
    );

    expect(ids(await found.first), ['older', 'old']);
  });
}
