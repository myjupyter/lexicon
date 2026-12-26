import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/data/repositories/word_repository.dart';
import 'package:lexicon/data/services/app_database.dart';

import '../../../testing/sample_words.dart';

void main() {
  late WordRepository repository;

  setUp(() {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    repository = WordRepository(database);
  });

  test('lists words newest first', () async {
    final run = russianRun(createdAt: DateTime(2026, 1, 1));
    final receive = englishReceive(createdAt: DateTime(2026, 1, 2));
    await repository.insert(receive);
    await repository.insert(run);

    expect(await repository.listNewestFirst(), [receive, run]);
  });

  test('finds a word by id', () async {
    await repository.insert(russianRun());

    expect(await repository.findById('run-id'), russianRun());
    expect(await repository.findById('missing'), isNull);
  });

  test('finds duplicates by lemma or entered word in any case', () async {
    final entry = russianRun(enteredWord: 'Ran', lemma: 'Run');
    await repository.insert(entry);

    expect(await repository.findByLemmaOrEnteredWord('RUN'), entry);
    expect(await repository.findByLemmaOrEnteredWord('ran'), entry);
    expect(await repository.findByLemmaOrEnteredWord('running'), isNull);
  });

  test('prefers a lemma match over an entered word match', () async {
    final see = russianRun(id: 'see', enteredWord: 'saw', lemma: 'see');
    final saw = russianRun(id: 'saw', enteredWord: 'sawing', lemma: 'saw');
    await repository.insert(see);
    await repository.insert(saw);

    expect(await repository.findByLemmaOrEnteredWord('saw'), saw);
  });

  test('deletes a word', () async {
    await repository.insert(russianRun());

    await repository.delete('run-id');

    expect(await repository.listNewestFirst(), isEmpty);
  });

  test('rejects a second word with the same lemma', () async {
    await repository.insert(russianRun());

    await expectLater(
      repository.insert(russianRun(id: 'other', lemma: 'RUN')),
      throwsA(isA<SqliteException>()),
    );
  });
}
