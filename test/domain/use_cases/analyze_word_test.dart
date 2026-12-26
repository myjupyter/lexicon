import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/data/repositories/settings_repository.dart';
import 'package:lexicon/data/repositories/word_repository.dart';
import 'package:lexicon/data/services/app_database.dart';
import 'package:lexicon/domain/models/analysis_result.dart';
import 'package:lexicon/domain/models/json_schema.dart';
import 'package:lexicon/domain/models/language_model.dart';
import 'package:lexicon/domain/use_cases/analyze_word.dart';

import '../../../testing/fakes.dart';
import '../../../testing/model_responses.dart';
import '../../../testing/sample_words.dart';

class ScriptedModel implements LanguageModel {
  final replies = <Object>[];
  final messages = <String>[];

  @override
  Future<String> generateJson({
    required String systemInstruction,
    required String userMessage,
    required JsonSchema responseSchema,
  }) async {
    messages.add(userMessage);
    final reply = replies.removeAt(0);
    return reply is String ? reply : throw reply;
  }
}

void main() {
  late ScriptedModel model;
  late WordRepository repository;
  late FakeKeyStore keyStore;
  late AnalyzeWord analyzeWord;

  setUp(() {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    model = ScriptedModel();
    repository = WordRepository(database);
    keyStore = FakeKeyStore('key');
    analyzeWord = AnalyzeWord(
      model: model,
      modelId: 'test-model',
      repository: repository,
      settings: SettingsRepository(
        preferences: FakePreferences(),
        keyStore: keyStore,
        keyVerifier: FakeKeyVerifier(),
      ),
    );
  });

  test('saves a valid entry for the trimmed input', () async {
    model.replies.add(okResponseText());

    final result = await analyzeWord(' ran ') as Analyzed;

    expect(model.messages, ['ran']);
    expect(result.entry.enteredWord, 'ran');
    expect(result.entry.lemma, 'run');
    expect((await repository.listNewestFirst()).map((entry) => entry.id), [
      result.entry.id,
    ]);
  });

  test('saves nothing for a misspelled word', () async {
    model.replies.add('{"status":"misspelled","suggestion":"receive"}');

    expect(await analyzeWord('recieve'), const Misspelled('receive'));
    expect(await repository.listNewestFirst(), isEmpty);
  });

  test('rejects empty and too long input without a request', () async {
    await expectLater(analyzeWord('  '), throwsA(isA<EmptyInput>()));
    await expectLater(analyzeWord('a' * 61), throwsA(isA<InputTooLong>()));
    expect(model.messages, isEmpty);
  });

  test('accepts input of exactly 60 characters', () async {
    model.replies.add('{"status":"not_a_word"}');

    expect(await analyzeWord('a' * 60), const NotAWord());
  });

  test('makes no request without a key', () async {
    keyStore.apiKey = null;

    await expectLater(analyzeWord('ran'), throwsA(isA<MissingApiKey>()));
    expect(model.messages, isEmpty);
  });

  for (final failure in <Object>[
    'not json',
    const Truncated(),
    const EmptyResponse(),
  ]) {
    test('recovers from $failure with one retry', () async {
      model.replies.addAll([failure, okResponseText()]);

      expect(await analyzeWord('ran'), isA<Analyzed>());
      expect(model.messages, hasLength(2));
    });
  }

  test('reports invalid output after two failures', () async {
    model.replies.addAll(['not json', const Truncated()]);

    await expectLater(analyzeWord('ran'), throwsA(isA<InvalidModelOutput>()));
    expect(model.messages, hasLength(2));
    expect(await repository.listNewestFirst(), isEmpty);
  });

  for (final failure in const <LanguageModelException>[
    RateLimited(),
    ServerError(),
    Network(),
    InvalidKey(),
    RegionUnsupported(),
    Blocked(),
  ]) {
    test('does not retry ${failure.runtimeType}', () async {
      model.replies.add(failure);

      await expectLater(analyzeWord('ran'), throwsA(same(failure)));
      expect(model.messages, hasLength(1));
    });
  }

  test('opens a saved word without a request', () async {
    await repository.insert(russianRun(enteredWord: 'Run', lemma: 'Run'));

    expect(await analyzeWord('run'), const AlreadySaved('run-id'));
    expect(model.messages, isEmpty);
  });

  test('discards a new result whose lemma is already saved', () async {
    await repository.insert(russianRun(enteredWord: 'run'));
    model.replies.add(okResponseText());

    expect(await analyzeWord('ran'), const AlreadySaved('run-id'));
    expect(await repository.listNewestFirst(), hasLength(1));
  });
}
