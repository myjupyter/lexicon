import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/data/repositories/word_repository.dart';
import 'package:lexicon/data/services/local_storage/app_database.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/word.dart';
import 'package:lexicon/domain/models/word_group.dart';

import '../../../testing/sample_words.dart';

void main() {
  late AppDatabase database;
  late WordRepository words;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    words = WordRepository(database);
    addTearDown(database.close);
  });

  Future<Word> saved([String id = 'run-id']) async =>
      (await words.findWord(id))!;

  Future<Word> insertTwoSenses() async {
    await words.insertWord(twoSenseRun().word);
    return saved();
  }

  List<String> senseIds(Word word) => [
    for (final group in word.groups)
      for (final sense in group.senses!) sense.id,
  ];

  Word withSenses(Word word, List<WordSense> senses) =>
      word.copyWith(groups: [word.groups.single.withSenses(senses)]);

  WordSense reworded(WordSense sense, {List<String>? translations}) =>
      WordSense(
        translations: translations ?? sense.translations,
        meaning: '${sense.meaning} Иначе.',
        grammar: sense.grammar,
        examples: sense.examples,
      );

  test(
    'reads senses back in order with ids for them and their group',
    () async {
      final word = await insertTwoSenses();

      expect(word.groups, twoSenseRun().word.groups);
      expect(word.groups.single.id, isNotEmpty);
      expect(senseIds(word).toSet(), hasLength(2));
      expect(senseIds(word), everyElement(isNotEmpty));
      final row = await database.select(database.words).getSingle();
      expect(row.groupsJson, isNot(contains('senses')));
      expect((await words.watchWord('run-id').first)!.word.groups, word.groups);
      expect(
        senseIds((await words.findByLanguage(Language.en)).single),
        senseIds(word),
      );
    },
  );

  test(
    'a rewritten sense keeps its id by id, meaning or translation',
    () async {
      final word = await insertTwoSenses();
      final [first, second] = senseIds(word);

      await words.updateWord(
        withSenses(word, [manageSense, reworded(runSense)]),
      );

      expect(senseIds(await saved()), [second, first]);

      await words.updateWord(await saved());

      expect(senseIds(await saved()), [second, first]);
    },
  );

  test('a sense left out of a rewrite is deleted', () async {
    final word = await insertTwoSenses();
    final [first, _] = senseIds(word);

    await words.updateWord(withSenses(word, [runSense]));

    expect(senseIds(await saved()), [first]);
    expect(await database.select(database.senses).get(), hasLength(1));
  });

  test('an unrelated sense gets a new id', () async {
    final word = await insertTwoSenses();

    await words.updateWord(withSenses(word, [joggingSense]));

    expect(senseIds(word), isNot(contains(senseIds(await saved()).single)));
  });

  test('a sense kept through a rewrite is still found by search', () async {
    final word = await insertTwoSenses();
    final [first, _] = senseIds(word);
    await words.setLearning('run-id', [first], isLearning: true);

    await words.updateWord(withSenses(word, [joggingSense]));

    for (final translation in (await saved()).translations) {
      expect(
        await words
            .watchMatchingCount(language: Language.en, query: translation)
            .first,
        1,
        reason: translation,
      );
    }
  });

  test('senses follow their word to its stable id', () async {
    final word = await insertTwoSenses();

    await words.markReady('run-id');

    final ready = await saved(words.currentId('run-id'));
    expect(ready.id, isNot('run-id'));
    expect(senseIds(ready), senseIds(word));
  });

  test('keeps at least one sense marked', () async {
    final [first, second] = senseIds(await insertTwoSenses());
    Future<List<bool>> marks() async => [
      for (final sense in (await saved()).groups.single.senses!)
        sense.isLearning,
    ];
    await words.setLearning('run-id', [first, second], isLearning: true);

    await words.setLearning('run-id', [first], isLearning: false);
    await words.setLearning('run-id', [second], isLearning: false);

    expect(await marks(), [false, true]);
  });

  test('remembers the model that filled the card last', () async {
    await words.insertWord(twoSenseRun().word);
    expect((await saved()).filledBy, isNull);

    await words.markFilled('run-id');
    expect((await saved()).filledBy, 'test-model');

    await words.updateWord((await saved()).copyWith(modelId: 'better-model'));
    expect((await saved()).filledBy, 'test-model');

    await words.markFilled('run-id');
    expect((await saved()).filledBy, 'better-model');
  });

  test('deleting a word deletes its senses', () async {
    await insertTwoSenses();

    await words.delete('run-id');

    expect(await database.select(database.senses).get(), isEmpty);
  });
}
