import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/data/repositories/language_repository.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/language_level.dart';
import 'package:lexicon/domain/models/language_model.dart';
import 'package:lexicon/domain/models/part_of_speech.dart';
import 'package:lexicon/domain/models/pipeline.dart';
import 'package:lexicon/domain/models/practice.dart';
import 'package:lexicon/domain/models/word.dart';
import 'package:lexicon/domain/use_cases/practice/practice.dart';
import 'package:lexicon/ui/practice/view_models/gap_session_bloc.dart';

import '../../../testing/fakes.dart';
import '../../../testing/memory_pipeline_store.dart';
import '../../../testing/model_responses.dart';
import '../../../testing/sample_words.dart';

void main() {
  late FakeWordRepository words;
  late FakePracticeRepository repository;
  late FakeLanguageModel model;
  late MemoryPipelineStore store;
  late LanguageRepository languages;

  setUp(() {
    model = FakeLanguageModel();
    store = MemoryPipelineStore();
    languages = fakeLanguages([Language.en, Language.fr]);
  });

  List<SavedWord> numbered(int count) => [
    for (var i = count - 1; i >= 0; i--) SavedWord(word: numberedWord(i)),
  ];

  GapSessionBloc create({
    List<SavedWord>? saved,
    Language language = Language.en,
    String? apiKey = 'key',
    int portion = 10,
  }) {
    words = FakeWordRepository(saved ?? numbered(2));
    repository = FakePracticeRepository(words);
    repository.savedSettings[(ExerciseType.gaps, language)] = PracticeSettings(
      exercise: ExerciseType.gaps,
      language: language,
      batchSize: portion,
    );
    final bloc = GapSessionBloc(
      practice: fakePractice(repository),
      reviews: fakeReviews(words, repository),
      gaps: fakePreparation(
        words: words,
        model: model,
        store: store,
        apiKey: apiKey,
      ),
      words: words,
      languages: languages,
      language: language,
      kind: SessionKind.today,
      random: Random(1),
    );
    addTearDown(bloc.close);
    return bloc;
  }

  Future<GapSessionState> send(
    GapSessionBloc bloc,
    GapSessionEvent event,
  ) async {
    bloc.add(event);
    await pumpEventQueue();
    return bloc.state;
  }

  Future<GapSessionBloc> prepared({
    List<SavedWord>? saved,
    Language language = Language.en,
    int portion = 10,
  }) async {
    final bloc = create(saved: saved, language: language, portion: portion);
    await send(bloc, const GapSessionRequested());
    return bloc;
  }

  Future<GapSessionBloc> started({
    List<SavedWord>? saved,
    Language language = Language.en,
    int portion = 10,
  }) async {
    final bloc = await prepared(
      saved: saved,
      language: language,
      portion: portion,
    );
    await send(bloc, const GapSessionStarted());
    return bloc;
  }

  void respondWith(String sentence, String answer) =>
      model.respond = (_) async => jsonEncode({
        'tasks': [gapItem(1, sentence: sentence, answer: answer)],
      });

  Future<GapSessionBloc> ranCard() {
    respondWith('She ___ to the bus.', 'ran');
    return started(saved: [detailedRun()]);
  }

  GapSessionCard cardOf(GapSessionState state) => state as GapSessionCard;

  test('asks a sense already answered in Cards today', () async {
    final bloc = create(saved: numbered(2));
    final today = practiceDay(DateTime.now());
    repository.progress['word-0-sense'] = SenseProgress(
      senseId: 'word-0-sense',
      score: 2,
      fullStreak: 1,
      dueDay: today,
      dueDays: {ExerciseType.cards: today + 2},
      lastScoredDay: today,
    );

    await send(bloc, const GapSessionRequested());
    final state = await send(bloc, const GapSessionStarted());

    expect(cardOf(state).total, 2);
  });

  test('names the asked meaning of each listed word', () async {
    final bloc = await prepared(saved: numbered(1));

    final listed = (bloc.state as GapSessionPreparing).words.single;

    expect(listed, (
      headword: 'word0',
      partOfSpeech: PartOfSpeech.verb,
      meaning: 'бежать, бегать',
    ));
  });

  test('lists the words and cannot start while waiting', () async {
    model.respond = (_) => Completer<String>().future;
    final bloc = create();

    await send(bloc, const GapSessionRequested());
    final state = await send(bloc, const GapSessionStarted());

    expect(
      state,
      isA<GapSessionPreparing>()
          .having((s) => s.words.map((w) => w.headword).toSet(), 'words', {
            'word0',
            'word1',
          })
          .having((s) => s.isReady, 'isReady', isFalse),
    );
  });

  test('keeps the list until the user starts', () async {
    final bloc = await prepared();

    expect((bloc.state as GapSessionPreparing).isReady, isTrue);
    expect(await send(bloc, const GapSessionStarted()), isA<GapSessionCard>());
  });

  test('scores nothing when left during preparation', () async {
    final response = Completer<String>();
    model.respond = (_) => response.future;
    final bloc = create();
    await send(bloc, const GapSessionRequested());

    await bloc.close();
    response.complete(await gapResponse(model.messages.single));
    await pumpEventQueue();

    expect(repository.events, isEmpty);
    expect(store.runs, isEmpty);
  });

  test('explains a failure and tries again', () async {
    model.respond = (_) async => throw const Network();
    final bloc = create();

    expect(
      await send(bloc, const GapSessionRequested()),
      const GapSessionFailed(StepError.network),
    );
    model.respond = gapResponse;

    expect(
      await send(bloc, const GapSessionRequested()),
      isA<GapSessionPreparing>().having((s) => s.isReady, 'isReady', isTrue),
    );
  });

  test('asks for a missing key', () async {
    final bloc = create(apiKey: null);

    expect(
      await send(bloc, const GapSessionRequested()),
      const GapSessionFailed(StepError.missingKey),
    );
  });

  test('leaves out a word with a bad task', () async {
    model.respond = (_) async => jsonEncode({
      'tasks': [
        gapItem(1, sentence: 'ran ___', answer: 'ran'),
        for (var id = 2; id <= 10; id++) gapItem(id),
      ],
    });

    final bloc = await prepared(saved: numbered(10));

    expect(
      bloc.state,
      isA<GapSessionPreparing>()
          .having((s) => s.words, 'words', hasLength(9))
          .having((s) => s.leftOut, 'leftOut', 1),
    );
    expect(cardOf(await send(bloc, const GapSessionStarted())).total, 9);
    expect(repository.events, isEmpty);
  });

  test('fails when no task is usable', () async {
    model.respond = (_) async => jsonEncode({'tasks': <Object>[]});

    final bloc = await prepared();

    expect(bloc.state, const GapSessionFailed(StepError.invalidOutput));
  });

  test('asks for the level of the studied language', () async {
    await languages.setLevel(Language.en, LanguageLevel.a2);

    await prepared();

    expect(model.instructions.single, contains('level A2'));
  });

  test('asks for the marked sense', () async {
    final saved = twoSenseRun();
    final group = saved.word.groups.single;

    await prepared(
      saved: [
        SavedWord(
          word: saved.word.copyWith(
            groups: [
              group.withSenses([
                group.senses!.first,
                marked(group.senses!.last),
              ]),
            ],
          ),
        ),
      ],
    );

    expect(model.messages.single, contains(manageSense.meaning));
  });

  test('shows a gap before the answer and the word after it', () async {
    final bloc = await ranCard();

    final card = cardOf(bloc.state);
    expect(card.task.sentence, 'She ___ to the bus.');
    expect(card.clue, isNull);
    expect(card.result, isNull);

    final answered = cardOf(await send(bloc, const GapAnswerRevealed()));
    expect(answered.task.completed, 'She ran to the bus.');
    expect(answered.headword, 'run');
    expect(answered.showsTranslation, isTrue);
  });

  test('scores the form of the sentence with 1', () async {
    final bloc = await ranCard();

    await send(bloc, const GapAnswerChecked('ran'));

    expect(repository.events.single.result, ReviewResult.typed);
  });

  test('asks to change the form of the right word', () async {
    final bloc = await ranCard();

    final card = cardOf(await send(bloc, const GapAnswerChecked('run')));

    expect(card.isWrongForm, isTrue);
    expect(card.isWrong, isFalse);
    expect(repository.events, isEmpty);
    await send(bloc, const GapAnswerChecked('walked'));
    expect(cardOf(bloc.state).isWrong, isTrue);
    expect(cardOf(bloc.state).isWrongForm, isFalse);
  });

  test('spends no attempt on a wrong form', () async {
    final bloc = await ranCard();

    await send(bloc, const GapAnswerChecked('run'));
    expect(cardOf(bloc.state).attemptsLeft, 3);
    await send(bloc, const GapAnswerChecked('ran'));

    expect(repository.events.single.result, ReviewResult.typed);
  });

  test('fails a sense on the third wrong answer', () async {
    final bloc = await ranCard();

    await send(bloc, const GapAnswerChecked('walked'));
    await send(bloc, const GapAnswerChecked('run'));
    await send(bloc, const GapAnswerChecked('walked'));
    expect(cardOf(bloc.state).attemptsLeft, 1);
    expect(repository.events, isEmpty);
    final card = cardOf(await send(bloc, const GapAnswerChecked('walked')));

    expect(card.result, ReviewResult.missed);
    expect(repository.events.single.result, ReviewResult.missed);
  });

  test('accepts a French word without its accent', () async {
    respondWith('Une ___.', 'école');
    final bloc = await started(saved: [frenchWord()], language: Language.fr);

    await send(bloc, const GapAnswerChecked('ecole'));

    expect(repository.events.single.result, ReviewResult.accent);
  });

  test('scores an answer after the translation with 0.5', () async {
    final bloc = await ranCard();

    final card = cardOf(await send(bloc, const TranslationRequested()));
    expect(card.clue, 'бежать, бегать');
    await send(bloc, const GapAnswerChecked('ran'));

    expect(repository.events.single.result, ReviewResult.hinted);
  });

  test('offers four options with one saved word', () async {
    final bloc = await ranCard();

    final card = cardOf(await send(bloc, const GapChoiceRequested()));
    expect(card.options, unorderedEquals(['ran', 'sat', 'ate', 'sang']));
    await send(bloc, const GapOptionChosen('ran'));

    expect(repository.events.single.result, ReviewResult.chosen);
  });

  test('scores a wrong choice with 0', () async {
    final bloc = await ranCard();
    await send(bloc, const GapChoiceRequested());

    final card = cardOf(await send(bloc, const GapOptionChosen('sat')));

    expect(card.result, ReviewResult.wrongChoice);
  });

  test('scores a revealed answer with 0', () async {
    final bloc = await ranCard();

    await send(bloc, const GapAnswerRevealed());

    expect(repository.events.single.result, ReviewResult.revealed);
  });

  test('runs to the summary without the model', () async {
    final bloc = await started();
    model.respond = (_) async => throw const Network();

    for (var i = 0; i < 2; i++) {
      await send(bloc, GapAnswerChecked(cardOf(bloc.state).headword));
      expect(repository.events, hasLength(i + 1));
      await send(bloc, const NextGapRequested());
    }

    expect(
      bloc.state,
      isA<GapSessionSummary>().having((s) => s.full, 'full', hasLength(2)),
    );
    expect(model.messages, hasLength(1));
  });

  test('shows the same sentence again after a failure', () async {
    final bloc = await started(portion: 1);
    final first = cardOf(bloc.state);

    await send(bloc, const GapAnswerRevealed());
    final again = cardOf(await send(bloc, const NextGapRequested()));

    expect(again.isSecondLook, isTrue);
    expect(again.task, first.task);
    expect(model.messages, hasLength(1));
    await send(bloc, const GapAnswerChecked('word0'));
    expect(
      await send(bloc, const NextGapRequested()),
      isA<GapSessionSummary>().having((s) => s.failed, 'failed', hasLength(1)),
    );
    expect(repository.events.last.mode, PracticeMode.secondLook);
  });

  test('ends at once when nothing is due', () async {
    final bloc = await prepared(saved: const []);

    expect(bloc.state, const GapSessionSummary());
    expect(model.messages, isEmpty);
  });
}
