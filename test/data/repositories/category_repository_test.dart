import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/data/repositories/category_repository.dart';
import 'package:lexicon/data/repositories/word_repository.dart';
import 'package:lexicon/data/services/local_storage/app_database.dart';
import 'package:lexicon/domain/models/category.dart';

import '../../../testing/sample_words.dart';

void main() {
  late WordRepository words;
  late CategoryRepository categories;

  setUp(() async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    words = WordRepository(database);
    categories = CategoryRepository(database);
    await words.insertWord(russianRun().word);
  });

  Future<List<Category>> saved() => categories.watchCategories().first;

  Future<CategoryAssignments> assignments() =>
      categories.watchAssignments().first;

  test('creates categories oldest first with trimmed names', () async {
    final food = await categories.create(name: '  Food ', icon: '🍎');
    final travel = await categories.create(name: 'Travel', icon: '');

    expect(await saved(), [food, travel]);
    expect(food.label, '🍎 Food');
    expect(travel.label, 'Travel');
  });

  test('rejects a Cyrillic name that differs only in case', () async {
    await categories.create(name: 'Еда');
    final other = await categories.create(name: 'Дом');

    await expectLater(
      categories.create(name: ' еда '),
      throwsA(isA<CategoryNameTaken>()),
    );
    await expectLater(
      categories.edit(other.id, name: 'ЕДА'),
      throwsA(isA<CategoryNameTaken>()),
    );
    expect((await saved()).map((category) => category.name), ['Еда', 'Дом']);
  });

  test('editing keeps the words and allows a change of case', () async {
    final food = await categories.create(name: 'Food', icon: '🍎');
    await categories.assign('run-id', food.id);

    final edited = await categories.edit(food.id, name: 'FOOD');

    expect(await saved(), [edited]);
    expect(edited.icon, isNull);
    expect(await assignments(), {
      'run-id': {food.id},
    });
  });

  test('assigns once and unassigns', () async {
    final food = await categories.create(name: 'Food');

    await categories.assign('run-id', food.id);
    await categories.assign('run-id', food.id);
    expect((await assignments()).wordCount(food.id), 1);

    await categories.unassign('run-id', food.id);
    expect(await assignments(), isEmpty);
  });

  test('deleting a category keeps its words', () async {
    final food = await categories.create(name: 'Food');
    await categories.assign('run-id', food.id);

    await categories.delete(food.id);

    expect(await saved(), isEmpty);
    expect(await assignments(), isEmpty);
    expect(await words.findWord('run-id'), isNotNull);
  });

  test('deleting a word keeps its categories', () async {
    final food = await categories.create(name: 'Food');
    await categories.assign('run-id', food.id);
    final counts = categories.watchAssignments().map(
      (assignments) => assignments.wordCount(food.id),
    );
    final countChanges = expectLater(counts, emitsInOrder([1, 0]));
    await pumpEventQueue();

    await words.delete('run-id');

    await countChanges;
    expect(await saved(), [food]);
  });
}
