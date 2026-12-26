import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/data/repositories/category_repository.dart';
import 'package:lexicon/data/repositories/word_repository.dart';
import 'package:lexicon/data/services/local_storage/app_database.dart';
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
    final first = await words.findPageEnd(pageSize: 2);
    expect(ids(await words.watchNewestFirst(until: first).first), ['4', '3']);

    final second = await words.findPageEnd(pageSize: 2, after: first);
    expect(ids(await words.watchNewestFirst(until: second).first), [
      '4',
      '3',
      '2',
      '1',
    ]);

    expect(await words.findPageEnd(pageSize: 2, after: second), isNull);
    expect(await words.watchCount().first, 5);
  });

  test('pages hold only words of the chosen categories', () async {
    final food = await categories.create(name: 'Food');
    final travel = await categories.create(name: 'Travel');
    for (final id in ['0', '2', '4']) {
      await categories.assign(id, food.id);
    }
    await categories.assign('4', travel.id);
    final categoryIds = {food.id, travel.id};

    final end = await words.findPageEnd(pageSize: 2, categoryIds: categoryIds);
    final pages = words.watchNewestFirst(until: end, categoryIds: categoryIds);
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
}
