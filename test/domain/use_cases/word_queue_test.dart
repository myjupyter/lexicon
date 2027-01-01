import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/utils/stable_id.dart';
import 'package:lexicon/data/repositories/context_repository.dart';
import 'package:lexicon/data/repositories/language_repository.dart';
import 'package:lexicon/data/repositories/pipeline_repository.dart';
import 'package:lexicon/data/repositories/settings_repository.dart';
import 'package:lexicon/data/repositories/word_repository.dart';
import 'package:lexicon/data/services/local_storage/app_database.dart';
import 'package:lexicon/domain/models/ai_provider.dart';
import 'package:lexicon/domain/models/json_schema.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/language_model.dart';
import 'package:lexicon/domain/models/language_profile.dart';
import 'package:lexicon/domain/models/part_of_speech.dart';
import 'package:lexicon/domain/models/pipeline.dart';
import 'package:lexicon/domain/models/source_context.dart';
import 'package:lexicon/domain/models/text_tokens.dart';
import 'package:lexicon/domain/models/word.dart';
import 'package:lexicon/domain/use_cases/conjugation/conjugation_pipeline.dart';
import 'package:lexicon/domain/use_cases/context/text_links.dart';
import 'package:lexicon/domain/use_cases/context/text_translator.dart';
import 'package:lexicon/domain/use_cases/context/translation_pipeline.dart';
import 'package:lexicon/domain/use_cases/enrichment/enrichment.dart';
import 'package:lexicon/domain/use_cases/pipeline/pipeline_worker.dart';
import 'package:lexicon/domain/use_cases/resume_triggers.dart';
import 'package:lexicon/domain/use_cases/word_queue.dart';

import '../../../testing/fakes.dart';
import '../../../testing/model_responses.dart';

class ScriptedModel implements LanguageModel {
  final requests = <String>[];
  final instructions = <String>[];
  final modelIds = <String>[];
  FutureOr<Map<String, dynamic>> Function(String message) respond = (message) =>
      message.startsWith('Word:') ? groupResponse() : classifyResponse();
  FutureOr<Map<String, dynamic>> Function(String message, JsonSchema schema)
  describe = (_, schema) => detailsResponse(schema);
  FutureOr<Map<String, dynamic>> Function(String message, JsonSchema schema)
  conjugate = (_, schema) => conjugationResponse(schema);

  FutureOr<Map<String, dynamic>> Function(String text) translate = (_) => {
    'translation': 'Перевод.',
  };

  FutureOr<String> Function(String message) match = (_) => '1.1';

  @override
  Future<String> generateJson({
    required String modelId,
    required String systemInstruction,
    required String userMessage,
    required JsonSchema responseSchema,
  }) async {
    final isDetails = responseSchema.properties!.containsKey('forms');
    final isConjugation = responseSchema.properties!.containsKey('present');
    final isTranslation = responseSchema.properties!.containsKey('translation');
    final isMatch = responseSchema.properties!.containsKey('sense');
    final request = userMessage.split('\n').take(2).join(', ');
    requests.add(switch (null) {
      _ when isTranslation => 'Translation of $request',
      _ when isMatch => 'Match of ${userMessage.split('\n')[2]}',
      _ when isDetails => 'Details of $request',
      _ when isConjugation => 'Conjugation of $request',
      _ => request,
    });
    instructions.add(systemInstruction);
    modelIds.add(modelId);
    return jsonEncode(switch (null) {
      _ when isTranslation => await translate(userMessage),
      _ when isMatch => {'sense': await match(userMessage)},
      _ when isDetails => await describe(userMessage, responseSchema),
      _ when isConjugation => await conjugate(userMessage, responseSchema),
      _ => await respond(userMessage),
    });
  }
}

void main() {
  late ScriptedModel model;
  late WordRepository words;
  late ContextRepository contexts;
  late PipelineRepository pipeline;
  late SettingsRepository settings;
  late LanguageRepository languages;
  late PipelineWorker worker;
  late WordQueue queue;
  late List<String> duplicates;

  late AppDatabase database;

  void build({String? apiKey = 'secret-1234'}) {
    database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    model = ScriptedModel();
    words = WordRepository(database);
    contexts = ContextRepository(database);
    pipeline = PipelineRepository(database);
    settings = fakeSettings(apiKey: apiKey, model: model);
    languages = LanguageRepository(FakePreferences());
    duplicates = [];
    final links = TextLinks(
      contexts: contexts,
      words: words,
      pipeline: pipeline,
    );
    final enrichment = enrichmentPipeline(
      settings: settings,
      words: words,
      contexts: contexts,
      links: links,
      onDuplicate: duplicates.add,
    );
    worker = PipelineWorker(
      store: pipeline,
      pipelines: [
        enrichment,
        conjugationPipeline(settings: settings, words: words),
        translationPipeline(
          translator: TextTranslator(ModelRequests(settings: settings)),
          contexts: contexts,
        ),
      ],
      heldLanes: () async => {
        for (final language in await languages.hidden()) language.code,
      },
    );
    addTearDown(worker.dispose);
    var added = 0;
    queue = WordQueue(
      words: words,
      contexts: contexts,
      links: links,
      pipeline: pipeline,
      settings: settings,
      languages: languages,
      worker: worker,
      enrichment: enrichment,
      duplicates: const Stream.empty(),
      now: () => DateTime(2026, 1, 1, 0, added++),
    );
  }

  String meanings(String word, String part) =>
      'Word: $word, Part of speech: $part';

  String details(String word, String part) =>
      'Details of ${meanings(word, part)}';

  setUp(() async {
    build();
    await languages.choose({Language.en});
  });

  Future<String> addAndFinish(String input) async {
    final added = await queue.add(input);
    await queue.wake();
    return words.currentId(added.wordId);
  }

  Future<PipelineRun?> runOf(String wordId) => pipeline.findRunForSubject(
    Subject(wordSubjectType, words.currentId(wordId)),
    enrichPipeline,
  );

  Future<Word> wordOf(String wordId) async =>
      (await words.findWord(words.currentId(wordId)))!;

  SelectedExpression selected(String text, String word) {
    final token = tokenize(text).firstWhere((each) => each.text == word);
    return SelectedExpression.of([token]);
  }

  Future<bool> saveFrom(
    String text,
    List<String> selection, {
    String? translation,
  }) => queue.addFromText(
    language: Language.en,
    text: text,
    expressions: [for (final word in selection) selected(text, word)],
    translation: translation,
  );

  Future<List<SavedWord>> saved() =>
      words.watchNewestFirst(language: Language.en).first;

  Future<String> idOf(String input) async =>
      (await words.findIdByInput(input, language: Language.en))!;

  group('refill', () {
    Map<String, dynamic> meaning(String text) {
      final response = groupResponse();
      ((response['senses'] as List).first as Map)['meaning'] = text;
      return response;
    }

    Future<String> addFilled() async {
      model.respond = (message) => message.startsWith('Word:')
          ? meaning('old meaning')
          : classifyResponse();
      return addAndFinish('run');
    }

    Future<void> refill(String wordId) async {
      await queue.refill(wordId);
      await queue.wake();
    }

    test('writes the content again with the current model', () async {
      final wordId = await addFilled();
      final before = await wordOf(wordId);
      await settings.setModelId('better-model');
      model.requests.clear();
      model.modelIds.clear();
      model.respond = (message) => message.startsWith('Word:')
          ? meaning('new meaning')
          : classifyResponse();

      await refill(wordId);

      final after = await wordOf(wordId);
      expect((await runOf(wordId))!.status, PipelineStatus.done);
      expect(after.lemma, before.lemma);
      expect(after.createdAt, before.createdAt);
      expect(after.modelId, 'better-model');
      expect(after.groups.first.senses!.first.meaning, 'new meaning');
      expect(model.requests.first, before.headword);
      expect(model.modelIds, everyElement('better-model'));
    });

    test('keeps the card when the model reads another word', () async {
      final wordId = await addFilled();
      final before = await wordOf(wordId);
      model.respond = (message) => message.startsWith('Word:')
          ? meaning('new meaning')
          : classifyResponse(lemma: 'something else');

      await refill(wordId);

      final after = await wordOf(wordId);
      expect(after.lemma, before.lemma);
      expect(after.groups.length, before.groups.length);
      expect(after.groups.first.senses!.first.meaning, 'new meaning');
    });

    test('corrects the transcription of a card with one meaning', () async {
      final wordId = await addFilled();
      final word = await wordOf(wordId);
      await words.updateWord(
        word.copyWith(
          groups: [for (final group in word.groups) group.withHint('move')],
        ),
      );
      model.respond = (message) => message.startsWith('Word:')
          ? meaning('new meaning')
          : classifyResponse(groups: const [('verb', '/fixed/')]);

      await refill(wordId);

      final group = (await wordOf(wordId)).groups.single;
      expect(group.transcription, '/fixed/');
      expect(group.hint, 'move');
    });

    test('keeps the old content until new content arrives', () async {
      final wordId = await addFilled();
      final before = await wordOf(wordId);
      model.respond = (message) => message.startsWith('Word:')
          ? throw const InvalidKey()
          : classifyResponse();

      await refill(wordId);

      final after = await wordOf(wordId);
      expect((await runOf(wordId))!.status, isNot(PipelineStatus.done));
      expect(after.groups.first.senses, before.groups.first.senses);
      expect(after.groups.first.details, before.groups.first.details);
    });

    Future<void> mark(String senseId) =>
        (database.update(database.senses)
              ..where((senses) => senses.id.equals(senseId)))
            .write(const SensesCompanion(isLearning: Value(true)));

    Future<List<SenseRow>> markedRows() => (database.select(
      database.senses,
    )..where((senses) => senses.isLearning)).get();

    test('names the model of the latest fill', () async {
      final wordId = await addFilled();
      expect((await wordOf(wordId)).filledBy, isNotNull);
      await settings.setModelId('better-model');

      await refill(wordId);

      expect((await wordOf(wordId)).filledBy, 'better-model');
    });

    test('names no model for a word that was not filled', () async {
      model.respond = (_) => throw const Network();

      final added = await queue.add('run');
      await queue.wake();

      expect((await wordOf(added.wordId)).filledBy, isNull);
    });

    test('keeps the mark of a reworded sense', () async {
      final wordId = await addFilled();
      final before = (await wordOf(wordId)).groups.single.senses!.single;
      await mark(before.id);
      model.respond = (message) => message.startsWith('Word:')
          ? meaning('new meaning')
          : classifyResponse();

      await refill(wordId);

      final senses = (await wordOf(wordId)).groups.single.senses!;
      expect(senses.single.meaning, 'new meaning');
      expect(senses.single.id, before.id);
      expect(await markedRows(), hasLength(1));
    });

    test('keeps a marked sense the new content does not repeat', () async {
      final wordId = await addFilled();
      final before = (await wordOf(wordId)).groups.single.senses!.single;
      await mark(before.id);
      model.respond = (message) {
        if (!message.startsWith('Word:')) return classifyResponse();
        final response = meaning('another meaning');
        ((response['senses'] as List).first as Map)['translations'] = [
          'управлять',
        ];
        return response;
      };

      await refill(wordId);

      final senses = (await wordOf(wordId)).groups.single.senses!;
      expect(senses.map((sense) => sense.meaning), [
        'another meaning',
        'old meaning',
      ]);
      expect(senses.last.id, before.id);
      expect((await markedRows()).single.id, before.id);
    });

    test('keeps the part of speech of a practised sense', () async {
      model.respond = (message) => message.startsWith('Word:')
          ? meaning('old meaning')
          : classifyResponse(groups: [('verb', '/rʌn/'), ('noun', '/rʌn/')]);
      final wordId = await addAndFinish('run');
      final noun = (await wordOf(wordId)).groups.last;
      await (database.update(database.senses)
            ..where((senses) => senses.groupId.equals(noun.id)))
          .write(const SensesCompanion(dueDay: Value(1)));
      model.respond = (message) => message.startsWith('Word:')
          ? meaning('new meaning')
          : classifyResponse();

      await refill(wordId);

      final groups = (await wordOf(wordId)).groups;
      expect(groups.map((group) => group.partOfSpeech), [
        PartOfSpeech.verb,
        noun.partOfSpeech,
      ]);
      expect(groups.last.id, noun.id);
      expect(
        groups.last.senses!.map((sense) => (sense.id, sense.meaning)),
        noun.senses!.map((sense) => (sense.id, sense.meaning)),
      );
      expect((await runOf(wordId))!.status, PipelineStatus.done);
    });

    test('keeps the old content when the request fails', () async {
      final wordId = await addFilled();
      final before = await wordOf(wordId);
      model.respond = (_) => throw const InvalidKey();

      await refill(wordId);

      expect((await wordOf(wordId)).groups, before.groups);
    });
  });

  group('saving from a text', () {
    const text = 'They run and jump.';

    setUp(
      () => model.respond = (message) => switch (message) {
        _ when message.startsWith('Word:') => groupResponse(),
        _ => classifyResponse(lemma: message.split('\n').first),
      },
    );

    test('saves every word with the text and queues them', () async {
      final needsAiSetup = await saveFrom(text, ['run', 'jump']);

      expect(needsAiSetup, isFalse);
      expect((await saved()).map((each) => each.word.enteredWord), [
        'jump',
        'run',
      ]);
      final link = (await contexts.findByWord(await idOf('jump'))).single;
      expect(link.context.text, text);
      expect(link.link.spans, const [WordSpan(13, 17)]);
      await queue.wake();
      expect(model.requests.first, 'Translation of $text');
      expect((await contexts.find(link.context.id))!.translation, 'Перевод.');
    });

    test('keeps a translation that was already received', () async {
      await saveFrom(text, ['run'], translation: 'Готово.');
      await queue.wake();

      final link = (await contexts.findByWord(await idOf('run'))).single;
      expect(link.context.translation, 'Готово.');
      expect(model.requests, isNot(contains('Translation of $text')));
    });

    test('adds the text to a saved word instead of a second one', () async {
      final id = await addAndFinish('run');

      await saveFrom(text, ['run']);
      await queue.wake();

      expect(await saved(), hasLength(1));
      expect(await contexts.findByWord(id), hasLength(1));
    });

    test('links a word selected twice once', () async {
      const repeated = 'Run, run!';
      await queue.addFromText(
        language: Language.en,
        text: repeated,
        expressions: [
          for (final token in tokenize(repeated))
            SelectedExpression.of([token]),
        ],
      );

      expect(await saved(), hasLength(1));
      final link = (await contexts.findByWord(await idOf('run'))).single;
      expect(link.link.spans, const [WordSpan(0, 3), WordSpan(5, 8)]);
    });

    test('saves without a key and says it is missing', () async {
      build(apiKey: null);
      await languages.choose({Language.en});

      expect(await saveFrom(text, ['run']), isTrue);
      expect(await saved(), hasLength(1));
    });

    test('saves nothing without a selection', () async {
      await expectLater(saveFrom(text, []), throwsA(isA<EmptyInput>()));
      expect(await saved(), isEmpty);
    });
  });

  group('checking a word with its text', () {
    const text = 'Je suis fatigué.';

    Future<String> check(List<bool?> used) async {
      final lemmas = ['être', 'suivre'];
      model.respond = (message) => message.startsWith('Word:')
          ? groupResponse()
          : variantsResponse([
              for (final (index, isUsed) in used.indexed)
                {
                  ...variantResponse(lemma: lemmas[index]),
                  'usedInText': ?isUsed,
                },
            ]);
      await saveFrom(text, ['suis']);
      await queue.wake();
      return idOf('suis');
    }

    test('sends the word with its newest text', () async {
      await check([true]);

      expect(model.requests, contains('suis, Text: $text'));
      expect(model.instructions.join(), contains('usedInText'));
    });

    test('takes the only variant the text means', () async {
      final word = await wordOf(await check([true, false]));

      expect(word.lemma, 'être');
      expect(word.variants.map((each) => each.lemma), ['suivre']);
      expect(word.groups.single.senses, isNotNull);
    });

    for (final (name, used) in [
      ('several variants', [true, true]),
      ('none', [false, false]),
    ]) {
      test('asks which word when the text means $name', () async {
        final id = await check(used);

        expect((await runOf(id))!.error, StepError.ambiguous);
        expect((await wordOf(id)).variants, hasLength(2));
      });
    }

    test('adds a variant with another lemma as its own word', () async {
      final id = await check([true, false]);

      final separate = await queue.addVariant(
        id,
        (await wordOf(id)).variants.single,
      );
      await queue.wake();

      expect(separate!.wasAlreadySaved, isFalse);
      final original = await wordOf(id);
      expect(original.lemma, 'être');
      expect(original.groups, hasLength(1));
      expect(original.variants, isEmpty);
      final added = (await saved()).first.word;
      expect(added.lemma, 'suivre');
      expect(added.groups.single.senses, isNotNull);
    });

    test('does not add a variant that is already saved', () async {
      model.respond = (message) => message.startsWith('Word:')
          ? groupResponse()
          : classifyResponse(lemma: 'suivre');
      await addAndFinish('suivre');
      final id = await check([true, false]);

      final separate = await queue.addVariant(
        id,
        (await wordOf(id)).variants.single,
      );

      expect(separate!.wasAlreadySaved, isTrue);
      expect(await saved(), hasLength(2));
      expect((await wordOf(id)).variants, isEmpty);
      await queue.wake();
    });

    test('sends a typed word alone', () async {
      await addAndFinish('run');

      expect(model.requests.first, 'run');
      expect(model.instructions.first, isNot(contains('usedInText')));
    });
  });

  group('moving a text to the word that is kept', () {
    const text = 'She ran home.';
    late String runId;

    Future<void> saveRunFirst() async {
      runId = await addAndFinish('run');
    }

    Future<void> expectTextOnRun() async {
      expect(await saved(), hasLength(1));
      expect((await contexts.findByWord(runId)).single.context.text, text);
    }

    test('when the input is a saved word', () async {
      await saveRunFirst();

      await saveFrom('Run!', ['Run']);

      expect((await contexts.findByWord(runId)).single.context.text, 'Run!');
      expect(await saved(), hasLength(1));
    });

    test('when the check finds a saved lemma', () async {
      await saveRunFirst();

      await saveFrom(text, ['ran']);
      await queue.wake();

      await expectTextOnRun();
    });

    test('when the saved lemma is chosen', () async {
      await saveRunFirst();
      model.respond = (_) =>
          variantsResponse([variantResponse(), variantResponse(lemma: 'ren')]);
      await saveFrom(text, ['ran']);
      await queue.wake();
      final ran = await wordOf(await idOf('ran'));

      await queue.choose(ran.id, [ran.variants.first]);
      await queue.wake();

      await expectTextOnRun();
    });

    test('follows the variant the text may mean on a split', () async {
      model.respond = (message) => message.startsWith('Word:')
          ? groupResponse()
          : variantsResponse([
              for (final (lemma, isUsed) in [
                ('first', false),
                ('second', true),
                ('third', true),
              ])
                {...variantResponse(lemma: lemma), 'usedInText': isUsed},
            ]);
      await saveFrom(text, ['ran']);
      await queue.wake();
      final ran = await wordOf(await idOf('ran'));

      await queue.choose(ran.id, ran.variants.sublist(0, 2));
      await queue.wake();

      expect((await wordOf(ran.id)).lemma, 'second');
      expect(await contexts.findByWord(words.currentId(ran.id)), hasLength(1));
      expect(await contexts.findByWord(await idOf('first')), isEmpty);
    });

    test('when a suggestion names a saved word', () async {
      await saveRunFirst();
      model.respond = (_) => {'status': 'misspelled', 'suggestion': 'run'};
      await saveFrom(text, ['ran']);
      await queue.wake();

      await queue.acceptSuggestion(await idOf('ran'));
      await queue.wake();

      await expectTextOnRun();
    });
  });

  group('matching the sense used in a text', () {
    const text = 'She runs a small shop.';

    setUp(
      () => model.respond = (message) => message.startsWith('Word:')
          ? groupResponse(senseCount: 2)
          : classifyResponse(groups: [('verb', '/rʌn/'), ('noun', '/rʌn/')]),
    );

    Future<ContextLink> linkOf(String wordId) async =>
        (await contexts.findByWord(wordId)).single.link;

    Future<String> saveAndFinish() async {
      await saveFrom(text, ['runs'], translation: 'Перевод.');
      await queue.wake();
      return idOf('run');
    }

    int matchRequests() => model.requests
        .where((request) => request.startsWith('Match of'))
        .length;

    Future<List<bool>> marksOf(String wordId) async => [
      for (final group in (await wordOf(wordId)).groups)
        for (final sense in group.senses!) sense.isLearning,
    ];

    test('marks the sense used in the text', () async {
      model.match = (_) => '2.2';

      final id = await saveAndFinish();

      expect(await marksOf(id), [false, false, false, true]);
    });

    test('marks the first sense of a typed word', () async {
      final id = await addAndFinish('run');

      expect(await marksOf(id), [true, false, false, false]);
    });

    test('marks the first sense when none fits the text', () async {
      model.match = (_) => 'none';

      final id = await saveAndFinish();

      expect(await marksOf(id), [true, false, false, false]);
    });

    test('leaves the marks when a later text is saved', () async {
      final id = await addAndFinish('run');
      model.match = (_) => '2.2';

      await saveFrom(text, ['runs'], translation: 'Перевод.');
      await queue.wake();

      expect((await linkOf(id)).senseId, isNotNull);
      expect(await marksOf(id), [true, false, false, false]);
    });

    test('sends the text, the picked words and the senses', () async {
      final sent = <String>[];
      model.match = (message) {
        sent.add(message);
        return '2.2';
      };

      final id = await saveAndFinish();

      expect(
        sent.single,
        startsWith(
          'Text: $text\nPicked words: runs\nDictionary form: run\n'
          'Senses:\n1.1 [verb] ',
        ),
      );
      final link = await linkOf(id);
      final sense = (await wordOf(id)).groups[1].senses![1];
      expect((link.senseId, link.matched), (sense.id, true));
      expect((await runOf(id))!.status, PipelineStatus.done);
    });

    test('runs after the groups and before the details', () async {
      await saveAndFinish();

      final kinds = [
        for (final request in model.requests) request.split(' ').first,
      ];
      expect(kinds, ['runs,', 'Word:', 'Word:', 'Match', 'Details', 'Details']);
    });

    test('marks no sense when none fits', () async {
      model.match = (_) => 'none';

      final id = await saveAndFinish();

      final link = await linkOf(id);
      expect((link.senseId, link.matched), (null, true));
    });

    test('fails on a sense that was not offered', () async {
      model.match = (_) => '9.9';

      final id = await saveAndFinish();

      expect((await runOf(id))!.error, StepError.invalidOutput);
    });

    test('matches a text attached to a finished word', () async {
      final id = await addAndFinish('run');

      await saveFrom(text, ['runs', 'runs']);
      await queue.wake();
      await queue.wake();

      expect((await linkOf(id)).matched, isTrue);
      expect(matchRequests(), 1);
    });

    test('matches after the word is chosen', () async {
      model.respond = (message) => message.startsWith('Word:')
          ? groupResponse()
          : variantsResponse([
              variantResponse(),
              variantResponse(lemma: 'ren'),
            ]);
      await saveFrom(text, ['runs']);
      await queue.wake();
      final word = await wordOf(await idOf('runs'));
      expect(matchRequests(), 0);

      await queue.choose(word.id, [word.variants.first]);
      await queue.wake();

      expect((await linkOf(words.currentId(word.id))).matched, isTrue);
    });

    test('matches again after a variant is added', () async {
      model.respond = (message) => message.startsWith('Word:')
          ? groupResponse()
          : variantsResponse([
              {...variantResponse(), 'usedInText': true},
              {...variantResponse(), 'usedInText': false},
            ]);
      final id = await saveAndFinish();

      await queue.addVariant(id, (await wordOf(id)).variants.single);
      await queue.wake();

      expect(matchRequests(), 2);
    });
  });

  test('adds to the active language with its run lane', () async {
    await languages.choose({Language.en, Language.fr});
    final english = await addAndFinish('run');
    await languages.activate(Language.fr);

    final french = await queue.add('run');
    await queue.wake();

    expect(french.wasAlreadySaved, isFalse);
    expect((await wordOf(english)).studiedLanguage, Language.en);
    expect((await wordOf(french.wordId)).studiedLanguage, Language.fr);
    expect((await runOf(french.wordId))!.lane, 'fr');
  });

  test('fills the words of a language once it is added back', () async {
    await languages.choose({Language.en, Language.fr});
    await languages.activate(Language.fr);
    final triggers = ResumeTriggers(
      worker: worker,
      connectivity: FakeConnectivity(),
      providerChanges: const Stream.empty(),
      languageChanges: languages.studiedChanges,
    );
    addTearDown(triggers.dispose);
    await triggers.start();
    model.respond = (_) => throw const Network();
    final french = await queue.add('pain');
    await queue.wake();
    await languages.choose({Language.en});
    await queue.wake();
    model.requests.clear();
    model.respond = (message) =>
        message.startsWith('Word:') ? groupResponse() : classifyResponse();

    await queue.wake();
    expect(model.requests, isEmpty);

    await languages.choose({Language.en, Language.fr});
    await pumpEventQueue();
    await queue.wake();

    expect((await runOf(french.wordId))!.status, PipelineStatus.done);
  });

  test('saves the word at once and fills it group by group', () async {
    model.respond = (message) => message.startsWith('Word:')
        ? groupResponse()
        : classifyResponse(
            lemma: 'record',
            groups: [('noun', '/ˈrɛkərd/'), ('verb', '/rɪˈkɔrd/')],
          );

    final id = await addAndFinish('  record ');

    expect(model.requests, [
      'record',
      'Word: record, Part of speech: noun',
      'Word: record, Part of speech: verb',
      'Details of Word: record, Part of speech: noun',
      'Details of Word: record, Part of speech: verb',
    ]);
    final word = await wordOf(id);
    expect(word.enteredWord, 'record');
    expect(word.groups.map((group) => group.senses!.length), [1, 1]);
    expect((await runOf(id))!.status, PipelineStatus.done);
  });

  test('rejects blank and too long input', () async {
    await expectLater(queue.add('  '), throwsA(isA<EmptyInput>()));
    await expectLater(queue.add('a' * 61), throwsA(isA<InputTooLong>()));
  });

  test('opens a saved word without a request', () async {
    final id = await addAndFinish('run');
    model.requests.clear();

    final added = await queue.add('RUN');

    expect(added.wordId, id);
    expect(added.wasAlreadySaved, isTrue);
    expect(model.requests, isEmpty);
  });

  test('removes a new word whose lemma is already saved', () async {
    await addAndFinish('run');
    model.requests.clear();

    final id = await addAndFinish('ran');

    expect(model.requests, ['ran']);
    expect(await words.findWord(id), isNull);
    expect(await runOf(id), isNull);
    expect(duplicates, ['run']);
  });

  test('keeps a word waiting while there is no key', () async {
    build(apiKey: null);
    await languages.choose({Language.en});

    final added = await queue.add('run');
    await queue.wake();

    expect(added.needsAiSetup, isTrue);
    expect(model.requests, isEmpty);
    expect((await runOf(added.wordId))!.status, PipelineStatus.pending);
    expect(queue.pause, StepError.missingKey);
  });

  test('keeps a word waiting while offline', () async {
    model.respond = (_) => throw const Network();

    final id = await addAndFinish('run');

    expect((await runOf(id))!.error, StepError.network);
    expect((await runOf(id))!.status, PipelineStatus.pending);
  });

  for (final (failure, error) in const [
    (InvalidKey(), StepError.invalidKey),
    (ModelUnavailable(), StepError.modelUnavailable),
  ]) {
    test('pauses after one attempt on ${failure.runtimeType}', () async {
      model.respond = (_) => throw failure;

      final first = await addAndFinish('run');
      final second = await queue.add('record');
      await queue.wake();

      expect(queue.pause, error);
      expect((await runOf(first))!.status, PipelineStatus.pending);
      expect((await runOf(second.wordId))!.status, PipelineStatus.pending);
    });
  }

  test('marks a blocked word failed', () async {
    model.respond = (_) => throw const Blocked();

    final id = await addAndFinish('run');

    expect((await runOf(id))!.status, PipelineStatus.failed);
    expect((await runOf(id))!.error, StepError.blocked);
  });

  test('asks twice for a valid answer and then fails the word', () async {
    model.respond = (_) => {'status': 'maybe'};

    final id = await addAndFinish('run');

    expect(model.requests, ['run', 'run']);
    expect((await runOf(id))!.error, StepError.invalidOutput);
  });

  test('retry sends only what is missing', () async {
    var verbAttempts = 0;
    model.respond = (message) {
      if (!message.startsWith('Word:')) {
        return classifyResponse(groups: [('noun', '/rʌn/'), ('verb', '/rʌn/')]);
      }
      if (message.contains('verb') && verbAttempts++ == 0) {
        throw const Blocked();
      }
      return groupResponse();
    };
    final id = await addAndFinish('run');
    expect((await wordOf(id)).groups.first.senses, isNotNull);
    expect((await wordOf(id)).groups.last.senses, isNull);
    model.requests.clear();

    await queue.retry(id);
    await queue.wake();

    expect(model.requests, [
      meanings('run', 'verb'),
      details('run', 'noun'),
      details('run', 'verb'),
    ]);
    expect((await runOf(id))!.status, PipelineStatus.done);
  });

  test('keeps a rejected word until the suggestion is accepted', () async {
    model.respond = (message) => switch (message) {
      'recieve' => {'status': 'misspelled', 'suggestion': 'receive'},
      'receive' => classifyResponse(lemma: 'receive'),
      _ => groupResponse(),
    };
    final id = await addAndFinish('recieve');
    expect((await runOf(id))!.status, PipelineStatus.needsInput);
    expect((await runOf(id))!.suggestion, 'receive');
    expect((await wordOf(id)).groups, isEmpty);

    expect(await queue.acceptSuggestion(id), id);
    await queue.wake();

    expect((await wordOf(id)).enteredWord, 'receive');
    expect((await runOf(id))!.status, PipelineStatus.done);
  });

  test('accepting an already saved suggestion opens that word', () async {
    model.respond = (message) => switch (message) {
      'recieve' => {'status': 'misspelled', 'suggestion': 'receive'},
      'receive' => classifyResponse(lemma: 'receive'),
      _ => groupResponse(),
    };
    final saved = await addAndFinish('receive');
    final misspelled = await addAndFinish('recieve');

    expect(await queue.acceptSuggestion(misspelled), saved);
    expect(await words.findWord(misspelled), isNull);
    expect(await runOf(misspelled), isNull);
  });

  test('a word deleted during its request does not reappear', () async {
    final gate = Completer<Map<String, dynamic>>();
    model.respond = (_) => gate.future;
    final added = await queue.add('run');
    await pumpEventQueue();

    await queue.delete(added.wordId);
    gate.complete(classifyResponse());
    await queue.wake();

    expect(await words.findWord(added.wordId), isNull);
    expect(await runOf(added.wordId), isNull);
    expect(model.requests, ['run']);
  });

  test('a model chosen between steps is used and recorded', () async {
    var recordedBefore = '';
    model.respond = (message) async {
      if (!message.startsWith('Word:')) {
        await settings.setModelId('gemini-next');
        return classifyResponse();
      }
      final savedId = await words.findIdByLemma(
        'run',
        language: Language.en,
        excludingId: '',
      );
      recordedBefore = (await wordOf(savedId!)).modelId;
      return groupResponse();
    };

    final id = await addAndFinish('run');

    expect(model.modelIds, [
      geminiProvider.defaultModelId,
      'gemini-next',
      'gemini-next',
    ]);
    expect(recordedBefore, geminiProvider.defaultModelId);
    expect((await wordOf(id)).modelId, 'gemini-next');
  });

  test('an unfinished word keeps the language it was added in', () async {
    model.respond = (_) => throw const Network();
    await addAndFinish('run');
    await settings.setNativeLanguage(Language.en);
    model.respond = (message) =>
        message.startsWith('Word:') ? groupResponse() : classifyResponse();

    await queue.wake();

    expect(model.instructions, contains(contains('Russian-speaking person')));
    expect(
      model.instructions,
      isNot(contains(contains('English-speaking person'))),
    );
  });

  Map<String, dynamic> Function(String) answering(
    List<Map<String, dynamic>> variants,
  ) =>
      (message) => message.startsWith('Word:')
      ? groupResponse()
      : variantsResponse(variants);

  final lie = [
    variantResponse(lemma: 'lie', hint: 'лежать'),
    variantResponse(lemma: 'lie', hint: 'лгать'),
  ];
  final suis = [
    variantResponse(lemma: 'être', hint: 'быть'),
    variantResponse(lemma: 'suivre', hint: 'следовать'),
  ];

  Future<ChoiceOutcome> choose(String wordId, List<int> indexes) async {
    final variants = (await wordOf(wordId)).variants;
    final outcome = await queue.choose(wordId, [
      for (final index in indexes) variants[index],
    ]);
    await queue.wake();
    return outcome;
  }

  Future<List<Word>> savedWords() async => [
    for (final saved
        in await words.watchNewestFirst(language: Language.en).first)
      saved.word,
  ];

  test('waits for a choice between several variants', () async {
    model.respond = answering(lie);

    final id = await addAndFinish('lie');

    expect(model.requests, ['lie']);
    expect((await runOf(id))!.status, PipelineStatus.needsInput);
    expect((await runOf(id))!.error, StepError.ambiguous);
    final word = await wordOf(id);
    expect(word.lemma, isNull);
    expect(word.groups, isEmpty);
    expect(word.variants.map((variant) => variant.hint), ['лежать', 'лгать']);
  });

  test('fills the next word while one waits for a choice', () async {
    model.respond = (message) => switch (message) {
      'lie' => variantsResponse(lie),
      'run' => classifyResponse(),
      _ => groupResponse(),
    };

    final waiting = await queue.add('lie');
    final next = await queue.add('run');
    await queue.wake();

    expect((await runOf(waiting.wordId))!.status, PipelineStatus.needsInput);
    expect((await runOf(next.wordId))!.status, PipelineStatus.done);
  });

  test('offers the same variants after a restart without a check', () async {
    model.respond = answering(lie);
    final id = await addAndFinish('lie');
    final offered = (await wordOf(id)).variants;
    model.requests.clear();

    await worker.start();

    expect(model.requests, isEmpty);
    expect((await runOf(id))!.status, PipelineStatus.needsInput);
    expect((await wordOf(id)).variants, offered);
  });

  test('puts chosen variants with one lemma on one card', () async {
    model.respond = answering(lie);
    final id = await addAndFinish('lie');
    model.requests.clear();

    final outcome = await choose(id, [0, 1]);

    expect(outcome.shownId, id);
    final word = (await savedWords()).single;
    expect(word.lemma, 'lie');
    expect(word.variants, isEmpty);
    expect(word.groups.map((group) => group.hint), ['лежать', 'лгать']);
    expect(word.groups.map((group) => group.senses!.length), [1, 1]);
    expect(model.requests, [
      meanings('lie', 'verb'),
      meanings('lie', 'verb'),
      details('lie', 'verb'),
      details('lie', 'verb'),
    ]);
    expect((await runOf(id))!.status, PipelineStatus.done);
  });

  test('keeps the unchosen variant of the lemma for later', () async {
    model.respond = answering(lie);
    final id = await addAndFinish('lie');

    await choose(id, [1]);

    final word = await wordOf(id);
    expect(word.groups.map((group) => group.hint), ['лгать']);
    expect(word.variants.map((variant) => variant.hint), ['лежать']);
  });

  test('saves and fills a word for each chosen lemma', () async {
    model.respond = answering(suis);
    final id = await addAndFinish('suis');
    model.requests.clear();

    await choose(id, [0, 1]);

    final saved = await savedWords();
    expect(
      saved.map((word) => word.lemma),
      unorderedEquals(['être', 'suivre']),
    );
    expect(saved.map((word) => word.enteredWord), ['suis', 'suis']);
    expect(saved.every((word) => word.groups.single.senses != null), isTrue);
    expect(model.requests, [
      meanings('être', 'verb'),
      details('être', 'verb'),
      meanings('suivre', 'verb'),
      details('suivre', 'verb'),
    ]);
  });

  test('adds only the lemma that is not saved yet', () async {
    model.respond = answering([suis.first]);
    final etre = await addAndFinish('être');
    model.respond = answering(suis);
    final id = await addAndFinish('suis');

    final outcome = await choose(id, [0, 1]);

    expect(outcome.alreadySaved, ['être']);
    expect(outcome.shownId, id);
    expect((await wordOf(id)).lemma, 'suivre');
    expect((await wordOf(etre)).lemma, 'être');
    expect(await savedWords(), hasLength(2));
  });

  test('opens a saved card when every chosen lemma is saved', () async {
    model.respond = answering([suis.first]);
    final etre = await addAndFinish('être');
    model.respond = answering(suis);
    final id = await addAndFinish('suis');

    final outcome = await choose(id, [0]);

    expect(outcome.shownId, etre);
    expect(outcome.alreadySaved, ['être']);
    expect(await words.findWord(id), isNull);
    expect(await runOf(id), isNull);
  });

  test('removes a new word whose only lemma is already saved', () async {
    model.respond = answering([variantResponse(lemma: 'lie')]);
    await addAndFinish('lie');
    model.respond = answering(lie);

    final id = await addAndFinish('lies');

    expect(await words.findWord(id), isNull);
    expect(duplicates, ['lie']);
  });

  test('ignores an empty or repeated choice', () async {
    model.respond = answering(lie);
    final id = await addAndFinish('lie');
    final offered = (await wordOf(id)).variants;

    await choose(id, []);
    expect((await runOf(id))!.status, PipelineStatus.needsInput);

    await choose(id, [0]);
    await queue.choose(id, offered);
    expect((await wordOf(id)).groups, hasLength(1));
  });

  Future<String> addWithOnlyLying() async {
    model.respond = answering(lie);
    final id = await addAndFinish('lie');
    await choose(id, [0]);
    model.requests.clear();
    return words.currentId(id);
  }

  test('adds another variant and fills only its groups', () async {
    final id = await addWithOnlyLying();
    final filled = (await wordOf(id)).groups;

    await queue.addVariant(id, (await wordOf(id)).variants.single);
    await queue.wake();

    final word = await wordOf(id);
    expect(word.groups.first, filled.single);
    expect(word.groups.map((group) => group.hint), ['лежать', 'лгать']);
    expect(word.groups.last.senses, isNotNull);
    expect(word.variants, isEmpty);
    expect(model.requests, [meanings('lie', 'verb'), details('lie', 'verb')]);
    expect((await runOf(id))!.status, PipelineStatus.done);
  });

  test('adds a variant while a request is running', () async {
    final gate = Completer<Map<String, dynamic>>();
    model.respond = answering(lie);
    final id = await addAndFinish('lie');
    model.respond = (_) => gate.future;
    final variants = (await wordOf(id)).variants;
    await queue.choose(id, [variants.first]);
    await pumpEventQueue();
    model.requests.clear();

    await queue.addVariant(id, variants.last);
    expect((await runOf(id))!.status, PipelineStatus.running);
    model.respond = (_) => groupResponse(senseCount: 2);
    gate.complete(groupResponse());
    await queue.wake();

    final word = await wordOf(id);
    expect(word.groups.map((group) => group.senses!.length), [1, 2]);
    expect(model.requests, [
      meanings('lie', 'verb'),
      details('lie', 'verb'),
      details('lie', 'verb'),
    ]);
    expect((await runOf(id))!.status, PipelineStatus.done);
  });

  test('chooses variants while another request is running', () async {
    model.respond = answering(lie);
    final id = await addAndFinish('lie');
    final gate = Completer<Map<String, dynamic>>();
    model.respond = (_) => gate.future;
    final other = await queue.add('run');
    await pumpEventQueue();
    model.requests.clear();

    await queue.choose(id, (await wordOf(id)).variants);
    model.respond = (_) => groupResponse();
    gate.complete(classifyResponse());
    await queue.wake();

    for (final wordId in [id, other.wordId]) {
      final word = await wordOf(wordId);
      expect(word.groups.map((group) => group.senses), everyElement(isNotNull));
      expect((await runOf(wordId))!.status, PipelineStatus.done);
    }
    final chosen = await wordOf(id);
    final asked = [
      for (final step in await pipeline.stepsOf((await runOf(id))!.id))
        if (step.kind == groupStep) step.argument,
    ];
    expect(asked, [for (final group in chosen.groups) group.id]);
  });

  test('adds a variant only once', () async {
    final id = await addWithOnlyLying();
    final other = (await wordOf(id)).variants.single;

    await queue.addVariant(id, other);
    await queue.addVariant(id, other);
    await queue.wake();

    expect((await wordOf(id)).groups, hasLength(2));
  });

  Map<String, dynamic> Function(String) classifiedAs(List<GroupSpec> groups) =>
      (message) => message.startsWith('Word:')
      ? groupResponse()
      : classifyResponse(groups: groups);

  test('asks for details after the meanings of every group', () async {
    model.respond = classifiedAs([
      ('noun', '/n/'),
      ('adverb', '/a/'),
      ('verb', '/v/'),
    ]);
    model.describe = (_, schema) =>
        detailsResponse(schema, forms: {'plural': 'runs', 'past': 'ran'});

    final id = await addAndFinish('run');

    expect(model.requests, [
      'run',
      meanings('run', 'noun'),
      meanings('run', 'adverb'),
      meanings('run', 'verb'),
      details('run', 'noun'),
      details('run', 'verb'),
    ]);
    final groups = (await wordOf(id)).groups;
    expect(
      groups.map(
        (group) => group.details?.forms.values.map((form) => form.text),
      ),
      [
        ['runs'],
        null,
        ['ran'],
      ],
    );
    final past = groups.last.details!.forms['past']!;
    expect(past.transcription, '/ran/');
    expect(past.examples.first.translation, 'Пример.');
    expect((await runOf(id))!.status, PipelineStatus.done);
  });

  test('sends no details request for other parts of speech', () async {
    model.respond = classifiedAs([('adverb', '/a/')]);

    final id = await addAndFinish('run');

    expect(model.requests, ['run', meanings('run', 'adverb')]);
    expect((await runOf(id))!.status, PipelineStatus.done);
  });

  test('keeps the meanings when details are invalid twice', () async {
    model.describe = (_, _) => {
      'attributes': {'type': 'strange'},
      'forms': <String, dynamic>{},
    };

    final id = await addAndFinish('run');

    expect(model.requests.skip(2), [
      details('run', 'verb'),
      details('run', 'verb'),
    ]);
    final group = (await wordOf(id)).groups.single;
    expect(group.senses, isNotNull);
    expect(group.details, isNull);
    expect((await runOf(id))!.status, PipelineStatus.failed);
    expect((await runOf(id))!.error, StepError.invalidOutput);
  });

  test('resumes with only the details that are missing', () async {
    model.describe = (_, _) => throw const Network();
    final id = await addAndFinish('run');
    model.requests.clear();
    model.describe = (_, schema) => detailsResponse(schema);

    await queue.wake();

    expect(model.requests, [details('run', 'verb')]);
    expect((await wordOf(id)).groups.single.details, isNotNull);
    expect((await runOf(id))!.status, PipelineStatus.done);
  });

  test('fills an added variant before retrying failed details', () async {
    model.respond = answering(lie);
    model.describe = (_, _) => throw const Blocked();
    final id = await addAndFinish('lie');
    await choose(id, [0]);
    expect((await runOf(id))!.status, PipelineStatus.failed);
    model.requests.clear();
    model.describe = (_, schema) => detailsResponse(schema);

    await queue.addVariant(id, (await wordOf(id)).variants.single);
    await queue.wake();

    expect(model.requests, [
      meanings('lie', 'verb'),
      details('lie', 'verb'),
      details('lie', 'verb'),
    ]);
    expect((await wordOf(id)).groups.map((group) => group.details != null), [
      true,
      true,
    ]);
    expect((await runOf(id))!.status, PipelineStatus.done);
  });

  test('collects the forms of a phrasal verb', () async {
    model.respond = (message) => message.startsWith('Word:')
        ? groupResponse()
        : classifyResponse(
            lemma: 'give up',
            groups: const [('phrasal_verb', '/ɡɪv ʌp/')],
          );
    model.describe = (_, schema) => detailsResponse(
      schema,
      forms: const {
        'past': 'gave up',
        'past_participle': 'given up',
        'third_person': 'gives up',
        'ing': 'giving up',
      },
    );

    final wordId = await addAndFinish('give up');

    final group = (await words.findWord(wordId))!.groups.single;
    expect(group.details!.forms['past']!.text, 'gave up');
    expect(conjugationFor(Language.en, group), isNotNull);
  });

  group('conjugation', () {
    late String verbId;

    Future<void> useFrench() async {
      await languages.choose({Language.fr});
      model.respond = (message) => message.startsWith('Word:')
          ? groupResponse()
          : classifyResponse(lemma: message);
    }

    Future<PipelineRun?> conjugationRunOf(String wordId) => pipeline
        .findRunForSubject(Subject(wordSubjectType, wordId), conjugatePipeline);

    Future<void> request([int groupIndex = 0]) async {
      await queue.requestConjugation(verbId, groupIndex);
      await queue.wake();
    }

    Iterable<String> conjugationRequests() =>
        model.requests.where((request) => request.startsWith('Conjugation of'));

    setUp(() async {
      await useFrench();
      model.describe = (_, schema) =>
          detailsResponse(schema, forms: const {'past_participle': 'aimé'});
      verbId = await addAndFinish('aimer');
    });

    test('is not requested when a verb is added and filled', () {
      expect(conjugationRequests(), isEmpty);
    });

    test('is requested once and saved on the group', () async {
      await request();

      final group = (await words.findWord(verbId))!.groups.single;
      expect(group.conjugation!['present']!.first.text, 'je present');
      expect((await conjugationRunOf(verbId))!.status, PipelineStatus.done);

      await request();

      expect(conjugationRequests(), hasLength(1));
    });

    test('leaves the word finished after invalid responses', () async {
      model.conjugate = (_, _) => {};

      await request();

      final run = (await conjugationRunOf(verbId))!;
      expect(run.status, PipelineStatus.failed);
      expect(run.error, StepError.invalidOutput);
      expect((await runOf(verbId))!.status, PipelineStatus.done);
      expect(conjugationRequests(), hasLength(2));

      await request();

      expect(conjugationRequests(), hasLength(2));

      model.conjugate = (_, schema) => conjugationResponse(schema);
      await queue.retryConjugation(verbId);
      await queue.wake();

      expect((await conjugationRunOf(verbId))!.status, PipelineStatus.done);
      expect(
        (await words.findWord(verbId))!.groups.single.conjugation,
        isNotNull,
      );
    });

    test('goes before waiting words', () async {
      final gate = Completer<void>();
      model.respond = (message) async {
        await gate.future;
        return message.startsWith('Word:')
            ? groupResponse()
            : classifyResponse(lemma: message);
      };
      model.requests.clear();

      await queue.add('chanter');
      await queue.add('danser');
      await queue.requestConjugation(verbId, 0);
      gate.complete();
      await queue.wake();

      expect(model.requests[1], startsWith('Conjugation of Word: aimer'));
    });

    test('is dropped with a deleted word', () async {
      final gate = Completer<void>();
      model.conjugate = (_, schema) async {
        await gate.future;
        return conjugationResponse(schema);
      };

      await queue.requestConjugation(verbId, 0);
      await queue.delete(verbId);
      gate.complete();
      await queue.wake();

      expect(await words.findWord(verbId), isNull);
      expect(await conjugationRunOf(verbId), isNull);
    });
  });
  test('keeps the id of a word until its whole run is done', () async {
    model.describe = (_, _) => throw const Blocked();
    final added = await queue.add('run');
    await queue.wake();

    expect((await runOf(added.wordId))!.status, PipelineStatus.failed);
    expect(words.currentId(added.wordId), added.wordId);
    expect((await words.findWord(added.wordId))!.lemma, 'run');

    model.describe = (_, schema) => detailsResponse(schema);
    await queue.retry(added.wordId);
    await queue.wake();

    final id = stableId('word', 'run', 'en');
    expect(words.currentId(added.wordId), id);
    expect((await runOf(id))!.status, PipelineStatus.done);
  });
}
