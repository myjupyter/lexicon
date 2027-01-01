import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/domain/models/gap_task.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/language_level.dart';
import 'package:lexicon/domain/models/language_model.dart';
import 'package:lexicon/domain/models/pipeline.dart';
import 'package:lexicon/domain/models/word.dart';
import 'package:lexicon/domain/use_cases/practice/gaps/gap_pipeline.dart';
import 'package:lexicon/domain/use_cases/practice/gaps/gap_preparation.dart';

import '../../../../../testing/fakes.dart';
import '../../../../../testing/memory_pipeline_store.dart';
import '../../../../../testing/model_responses.dart';
import '../../../../../testing/sample_words.dart';

void main() {
  late MemoryPipelineStore store;
  late FakeLanguageModel model;

  setUp(() {
    store = MemoryPipelineStore();
    model = FakeLanguageModel();
  });

  List<String> ids(int count) => [for (var i = 0; i < count; i++) 'word-$i'];

  List<AskedWord> asked(int count) => [
    for (final id in ids(count)) (wordId: id, senseId: '$id-sense'),
  ];

  GapPreparation preparation({int words = 3, String? apiKey = 'key'}) =>
      fakePreparation(
        words: FakeWordRepository([
          for (var i = 0; i < words; i++) SavedWord(word: numberedWord(i)),
        ]),
        model: model,
        store: store,
        apiKey: apiKey,
      );

  Future<PreparationResult> prepare(int count, {String? apiKey = 'key'}) =>
      preparation(
        words: count,
        apiKey: apiKey,
      ).prepare(Language.en, asked(count)).result;

  Matcher failsWith(StepError error) =>
      isA<PreparationFailed>().having((f) => f.error, 'error', error);

  test('asks for 25 words in batches of 10', () async {
    final result = await prepare(25);

    expect([
      for (final task in (result as PreparationReady).tasks) task.wordId,
    ], ids(25));
    expect(
      [
        for (final message in model.messages)
          (jsonDecode(message) as List).length,
      ],
      [10, 10, 5],
    );
    expect(store.runs, isEmpty);
  });

  test('asks for the given level', () async {
    await preparation()
        .prepare(Language.en, asked(1), level: LanguageLevel.c1)
        .result;

    expect(model.instructions.single, contains('level C1'));
  });

  test('returns the usable tasks of a partial response', () async {
    model.respond = (_) async => jsonEncode({
      'tasks': [gapItem(2), gapItem(1, sentence: 'No gap.')],
    });

    final result = await prepare(3);

    expect((result as PreparationReady).tasks.single.wordId, 'word-1');
  });

  test('fails when no task is usable', () async {
    model.respond = (_) async => jsonEncode({'tasks': <Object>[]});

    expect(await prepare(3), failsWith(StepError.invalidOutput));
    expect(store.runs, isEmpty);
  });

  test('asks twice before giving up on an invalid response', () async {
    model.respond = (_) async => 'nonsense';

    expect(await prepare(3), failsWith(StepError.invalidOutput));
    expect(model.messages, hasLength(2));
  });

  test('asks twice before giving up on a server error', () async {
    model.respond = (_) async => throw const ServerError();

    expect(await prepare(3), failsWith(StepError.serverError));
    expect(model.messages, hasLength(2));
  });

  test('does not wait for a rate limit', () async {
    model.respond = (_) async => throw const RateLimited();

    expect(await prepare(3), failsWith(StepError.rateLimited));
    expect(model.messages, hasLength(1));
  });

  test('fails offline and succeeds when tried again', () async {
    model.respond = (_) async => throw const Network();
    final gaps = preparation();

    expect(
      await gaps.prepare(Language.en, asked(3)).result,
      failsWith(StepError.network),
    );
    expect(store.runs, isEmpty);

    model.respond = gapResponse;
    expect(
      await gaps.prepare(Language.en, asked(3)).result,
      isA<PreparationReady>(),
    );
  });

  test('fails without a key', () async {
    expect(await prepare(3, apiKey: null), failsWith(StepError.missingKey));
    expect(model.messages, isEmpty);
  });

  test('stops when left midway', () async {
    final response = Completer<String>();
    model.respond = (_) => response.future;
    final started = preparation(words: 20).prepare(Language.en, asked(20));
    await pumpEventQueue();

    await started.cancel();
    response.complete(await gapResponse(model.messages.single));

    expect(await started.result, isA<PreparationCancelled>());
    expect(model.messages, hasLength(1));
    expect(store.runs, isEmpty);
  });

  test('discards leftover runs', () async {
    await store.insertRun(
      PipelineRun(
        id: 'left',
        subject: Subject(practiceSubjectType, Language.fr.code),
        type: prepareGapsPipeline,
        createdAt: DateTime(2026),
      ),
      generateSteps(asked(1), LanguageLevel.a1),
    );

    await preparation().discardLeftovers();

    expect(store.runs, isEmpty);
  });
}
