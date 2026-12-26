import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/data/services/app_database.dart';

void main() {
  test('inserts and reads a row', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    const row = WordRow(
      id: 'id',
      enteredWord: 'ran',
      lemma: 'run',
      lemmaKey: 'run',
      transcription: '/rʌn/',
      studiedLang: 'en',
      nativeLang: 'ru',
      sensesJson: '[]',
      modelId: 'test-model',
      createdAt: 1,
    );

    await database.into(database.words).insert(row);

    expect(await database.select(database.words).get(), [row]);
  });
}
