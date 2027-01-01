import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/data/repositories/context_repository.dart';
import 'package:lexicon/data/repositories/word_repository.dart';
import 'package:lexicon/data/services/local_storage/app_database.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/source_context.dart';
import 'package:lexicon/domain/models/word.dart';

import '../../../testing/sample_words.dart';

SourceContext sourceContext(String id, {int day = 1}) => SourceContext(
  id: id,
  studiedLanguage: Language.en,
  nativeLanguage: Language.ru,
  text: 'He gave it up.',
  createdAt: DateTime(2026, 1, day),
);

Word word(String id) => Word(
  id: id,
  enteredWord: id,
  studiedLanguage: Language.en,
  nativeLanguage: Language.ru,
  modelId: 'test-model',
  createdAt: DateTime(2026),
);

void main() {
  late AppDatabase database;
  late ContextRepository contexts;
  late WordRepository words;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    contexts = ContextRepository(database);
    words = WordRepository(database);
    await words.insertWord(word('gave'));
    await words.insertWord(word('up'));
  });

  test('watches the texts of a word, newest first', () async {
    await contexts.save(sourceContext('old'));
    await contexts.save(sourceContext('new', day: 2));
    for (final id in ['old', 'new']) {
      await contexts.link(
        wordId: 'gave',
        contextId: id,
        spans: const [WordSpan(3, 7)],
      );
    }
    await contexts.saveTranslation('new', 'Он бросил это.');

    final saved = await contexts.watchByWord('gave').first;

    expect(saved.map((each) => each.context.id), ['new', 'old']);
    expect(saved.first.context.translation, 'Он бросил это.');
    expect(saved.first.link.spans, const [WordSpan(3, 7)]);
  });

  test('keeps one link per word and text', () async {
    await contexts.save(sourceContext('text'));
    final first = await contexts.link(
      wordId: 'gave',
      contextId: 'text',
      spans: const [WordSpan(11, 13)],
    );

    final second = await contexts.link(
      wordId: 'gave',
      contextId: 'text',
      spans: const [WordSpan(3, 7)],
    );

    expect(second.id, first.id);
    expect(second.spans, const [WordSpan(3, 7), WordSpan(11, 13)]);
  });

  Future<String> savedSenseId() async {
    await words.insertWord(
      word('run').copyWith(groups: russianRun().word.groups),
    );
    return (await words.findWord('run'))!.groups.single.senses!.single.id;
  }

  test('saves the matched sense', () async {
    final senseId = await savedSenseId();
    await contexts.save(sourceContext('text'));
    final link = await contexts.link(
      wordId: 'gave',
      contextId: 'text',
      spans: const [],
    );

    await contexts.saveMatch(link.id, senseId: senseId);

    final saved = (await contexts.findByLink(link.id))!.link;
    expect((saved.senseId, saved.matched), (senseId, true));
  });

  test('moves links and forgets the matched sense', () async {
    await contexts.save(sourceContext('text'));
    final link = await contexts.link(
      wordId: 'gave',
      contextId: 'text',
      spans: const [WordSpan(3, 7)],
    );
    await contexts.saveMatch(link.id, senseId: await savedSenseId());

    final moved = await contexts.moveLinks(from: 'gave', to: 'up');

    expect(await contexts.findByWord('gave'), isEmpty);
    expect(moved.single.wordId, 'up');
    expect(moved.single.senseId, isNull);
    expect(moved.single.matched, isFalse);
  });

  test('deletes a text with its last word', () async {
    await contexts.save(sourceContext('text'));
    for (final id in ['gave', 'up']) {
      await contexts.link(wordId: id, contextId: 'text', spans: const []);
    }

    await words.delete('gave');
    expect(await contexts.find('text'), isNotNull);
    expect(await contexts.findByWord('up'), hasLength(1));

    await words.delete('up');
    expect(await contexts.find('text'), isNull);
  });
}
