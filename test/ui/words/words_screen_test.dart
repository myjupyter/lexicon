import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/ui/core/empty_state.dart';
import 'package:lexicon/ui/core/score_ring.dart';
import 'package:lexicon/domain/models/category.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/pipeline.dart';
import 'package:lexicon/domain/models/word.dart';
import 'package:lexicon/ui/lexicon_app.dart';
import 'package:lexicon/ui/words/view_models/category_draft_bloc.dart';
import 'package:lexicon/ui/words/view_models/words_bloc.dart';
import 'package:lexicon/ui/words/widgets/word_tile.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/fakes.dart';
import '../../../testing/sample_words.dart';
import '../../../testing/window.dart';

void main() {
  blocTest(
    'WordsBloc loads words',
    build: () => WordsBloc(
      language: Language.en,
      words: FakeWordRepository([russianRun()]),
      categories: FakeCategoryRepository(),
      queue: FakeWordQueue(),
    ),
    act: (bloc) => bloc.add(const WordsRequested()),
    expect: () => [
      WordsLoaded(words: [russianRun()], totalCount: 1),
    ],
  );

  late FakeWordRepository words;

  blocTest(
    'WordsBloc follows changes to the library',
    setUp: () => words = FakeWordRepository(),
    build: () => WordsBloc(
      language: Language.en,
      words: words,
      categories: FakeCategoryRepository(),
      queue: FakeWordQueue(),
    ),
    act: (bloc) async {
      bloc.add(const WordsRequested());
      await pumpEventQueue();
      words.add(russianRun());
    },
    expect: () => [
      const WordsLoaded(words: []),
      isA<WordsLoaded>(),
      WordsLoaded(words: [russianRun()], totalCount: 1),
    ],
  );

  List<SavedWord> numberedWords(int count) => [
    for (var index = 0; index < count; index++)
      russianRun(id: 'word-$index', enteredWord: 'word-$index'),
  ];

  blocTest(
    'WordsBloc loads words page by page',
    build: () => WordsBloc(
      language: Language.en,
      words: FakeWordRepository(numberedWords(5)),
      categories: FakeCategoryRepository(),
      queue: FakeWordQueue(),
      pageSize: 2,
    ),
    act: (bloc) async {
      bloc.add(const WordsRequested());
      for (var page = 0; page < 3; page++) {
        await pumpEventQueue();
        bloc.add(const WordsNextPageRequested());
      }
    },
    expect: () => [
      for (final (length, hasMore) in [(2, true), (4, true), (5, false)])
        isA<WordsLoaded>()
            .having((state) => state.words.length, 'words', length)
            .having((state) => state.hasMore, 'hasMore', hasMore),
    ],
  );

  WordsBloc searchableBloc({int pageSize = WordsBloc.defaultPageSize}) {
    final categories = FakeCategoryRepository(
      categories: [const Category(id: 'food', name: 'Food')],
      assignments: {
        'run-id': {'food'},
      },
    );
    return WordsBloc(
      language: Language.en,
      words: FakeWordRepository([englishReceive(), russianRun()], categories),
      categories: categories,
      queue: FakeWordQueue(),
      pageSize: pageSize,
    );
  }

  Future<void> send(WordsBloc bloc, List<WordsEvent> events) async {
    for (final event in [const WordsRequested(), ...events]) {
      bloc.add(event);
      await pumpEventQueue();
    }
  }

  TypeMatcher<WordsLoaded> loaded({
    required List<String> ids,
    String query = '',
    int filterCount = 0,
  }) => isA<WordsLoaded>()
      .having(
        (state) => [for (final saved in state.words) saved.word.id],
        'words',
        ids,
      )
      .having((state) => state.query, 'query', query)
      .having((state) => state.filters.length, 'filters', filterCount)
      .having((state) => state.hasMore, 'hasMore', false);

  blocTest(
    'WordsBloc keeps the search when all categories are shown',
    build: searchableBloc,
    act: (bloc) => send(bloc, const [
      WordsSearchChanged('бег'),
      WordsFilterToggled('food'),
      WordsFilterCleared(),
    ]),
    skip: 1,
    expect: () => [
      loaded(ids: ['run-id'], query: 'бег'),
      loaded(ids: ['run-id'], query: 'бег', filterCount: 1),
      loaded(ids: ['run-id'], query: 'бег'),
    ],
  );

  blocTest(
    'WordsBloc clears the search and the filter on reset',
    build: searchableBloc,
    act: (bloc) => send(bloc, const [
      WordsFilterToggled('food'),
      WordsSearchChanged('receive'),
      WordsViewReset(),
    ]),
    skip: 2,
    expect: () => [
      loaded(ids: [], query: 'receive', filterCount: 1),
      loaded(ids: ['receive-id', 'run-id']),
    ],
  );

  blocTest(
    'WordsBloc counts only matching words for more pages',
    build: () => searchableBloc(pageSize: 1),
    act: (bloc) => send(bloc, const [WordsSearchChanged('run')]),
    skip: 1,
    expect: () => [
      loaded(ids: ['run-id'], query: 'run'),
    ],
  );

  blocTest(
    'WordsBloc applies only the categories that exist',
    build: searchableBloc,
    act: (bloc) => send(bloc, const [
      WordsFilterApplied({'food', 'gone'}),
    ]),
    skip: 1,
    expect: () => [
      loaded(ids: ['run-id'], filterCount: 1),
    ],
  );

  blocTest(
    'CategoryDraftBloc keeps a draft of the applied filter',
    build: () => CategoryDraftBloc({'food'}),
    act: (bloc) => bloc
      ..add(const CategoryDraftToggled('travel', isChosen: true))
      ..add(const CategoryDraftToggled('food', isChosen: false))
      ..add(const CategoryDraftCleared()),
    expect: () => [
      {'food', 'travel'},
      {'travel'},
      <String>{},
    ],
  );

  Future<void> openApp(WidgetTester tester, FakeWordRepository words) async {
    await tester.pumpWidget(
      LexiconApp(
        authRepository: fakeAuthRepository(),
        reviews: fakeReviews(),
        reminders: fakeReminders(),
        gapPreparation: fakePreparation(),
        practice: fakePractice(),
        textTranslator: FakeTextTranslator(),
        draftRepository: fakeDrafts(),
        contextRepository: FakeContextRepository(),
        settingsRepository: fakeSettings(),
        languageRepository: fakeLanguages(),
        wordRepository: words,
        categoryRepository: FakeCategoryRepository(),
        emojiCatalog: FakeEmojiCatalog(),
        wordQueue: FakeWordQueue(words),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder card(String id) => find.byWidgetPredicate(
    (widget) => widget is WordTile && widget.saved.word.id == id,
  );

  Future<void> scrollToEnd(WidgetTester tester) async {
    for (var swipe = 0; swipe < 30; swipe++) {
      await tester.drag(find.byType(ListView), const Offset(0, -500));
      await tester.pumpAndSettle();
    }
  }

  for (final (window, rows) in [(narrowWindow, 70), (desktopWindow, 18)]) {
    testWidgets('scrolling to the end loads the older words at '
        '${window.width}', (tester) async {
      setWindowSize(tester, window);
      await openApp(tester, FakeWordRepository(numberedWords(70)));

      await scrollToEnd(tester);

      final list = tester.widget<ListView>(find.byType(ListView));
      expect(list.childrenDelegate.estimatedChildCount, rows);
      expect(card('word-69'), findsOneWidget);
    });
  }

  Set<double> columnsAt(WidgetTester tester) => {
    for (
      var index = 0;
      index < find.byType(WordTile).evaluate().length;
      index++
    )
      tester.getTopLeft(find.byType(WordTile).at(index)).dx,
  };

  for (final (window, columns) in [
    (narrowWindow, 1),
    (const Size(599, 800), 1),
    (desktopWindow, 4),
  ]) {
    testWidgets('shows $columns columns of cards at ${window.width}', (
      tester,
    ) async {
      setWindowSize(tester, window);
      await openApp(tester, FakeWordRepository(numberedWords(9)));

      expect(columnsAt(tester), hasLength(columns));
    });
  }

  testWidgets('orders cards left to right, then top to bottom', (tester) async {
    setWindowSize(tester, desktopWindow);
    await openApp(tester, FakeWordRepository(numberedWords(5)));

    Offset at(int index) => tester.getTopLeft(card('word-$index'));

    expect(at(1).dx, greaterThan(at(0).dx));
    expect(at(1).dy, at(0).dy);
    expect(at(4).dx, at(0).dx);
    expect(at(4).dy, greaterThan(at(0).dy));
  });

  String illustration(WidgetTester tester) =>
      (tester.widget<Image>(find.byType(Image)).image as AssetImage).assetName;

  for (final brightness in Brightness.values) {
    testWidgets('an empty library shows the ${brightness.name} illustration', (
      tester,
    ) async {
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

      await openApp(tester, FakeWordRepository());

      expect(find.text('No words yet'), findsOneWidget);
      expect(find.byType(EmptyState), findsOneWidget);
      expect(find.text('Add your first word to start.'), findsOneWidget);
      expect(find.text('Show all words'), findsNothing);
      expect(
        illustration(tester),
        'assets/images/empty_words_${brightness.name}.png',
      );
    });
  }

  testWidgets('the empty state scrolls in a short window', (tester) async {
    setWindowSize(tester, const Size(700, 300));
    await openApp(tester, FakeWordRepository());
    final line = find.text('Add your first word to start.');

    await tester.ensureVisible(line);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(tester.getBottomLeft(line).dy, lessThanOrEqualTo(300));
  });

  testWidgets('lists words in order with their previews', (tester) async {
    setWindowSize(tester, narrowWindow);
    await openApp(tester, FakeWordRepository([englishReceive(), russianRun()]));

    final receive = find.textContaining('receive  /rɪˈsiːv/');
    final run = find.textContaining('run  /rʌn/');
    expect(tester.getTopLeft(receive).dy, lessThan(tester.getTopLeft(run).dy));
    expect(find.text('бежать, бегать'), findsOneWidget);
    expect(
      find.text('To get something that someone gives you.'),
      findsOneWidget,
    );
  });

  testWidgets('shows the score only of words with marked meanings', (
    tester,
  ) async {
    setWindowSize(tester, narrowWindow);
    final saved = russianRun(id: 'marked-id');
    final group = saved.word.groups.single;
    await openApp(
      tester,
      FakeWordRepository([
        englishReceive(),
        SavedWord(
          word: saved.word.copyWith(
            groups: [
              group.withSenses([marked(group.senses!.single)]),
            ],
          ),
        ),
      ]),
    );

    expect(find.byType(ScoreRing), findsOneWidget);
    final ring = tester.widget<ScoreRing>(
      find.descendant(of: card('marked-id'), matching: find.byType(ScoreRing)),
    );
    expect(ring.score, 0);
  });

  testWidgets('marks unfinished words and follows their progress', (
    tester,
  ) async {
    final words = FakeWordRepository([
      unfilledWord(runState(PipelineStatus.pending)),
    ]);
    await openApp(tester, words);
    expect(find.text('recieve'), findsOneWidget);
    expect(find.text('Waiting'), findsOneWidget);

    Future<void> moveTo(PipelineRun run, String mark) async {
      words.replace(unfilledWord(run));
      await tester.pumpAndSettle();
      expect(find.text(mark), findsOneWidget, reason: mark);
    }

    await moveTo(runState(PipelineStatus.running), 'In progress');
    await moveTo(
      runState(PipelineStatus.pending, error: StepError.network),
      'Waiting · Needs an internet connection',
    );
    await moveTo(
      runState(PipelineStatus.failed, error: StepError.blocked),
      'Failed · Blocked by safety filters',
    );
    await moveTo(
      runState(
        PipelineStatus.needsInput,
        error: StepError.misspelled,
        suggestion: 'receive',
      ),
      'Did you mean “receive”?',
    );
    await moveTo(
      runState(PipelineStatus.needsInput, error: StepError.notAWord),
      'This does not look like a word',
    );
  });

  Future<FakeWordQueue> openWithQueue(WidgetTester tester) async {
    final words = FakeWordRepository([
      unfilledWord(runState(PipelineStatus.pending)),
    ]);
    final queue = FakeWordQueue(words);
    await tester.pumpWidget(
      LexiconApp(
        authRepository: fakeAuthRepository(),
        reviews: fakeReviews(),
        reminders: fakeReminders(),
        gapPreparation: fakePreparation(),
        practice: fakePractice(),
        textTranslator: FakeTextTranslator(),
        draftRepository: fakeDrafts(),
        contextRepository: FakeContextRepository(),
        settingsRepository: fakeSettings(),
        languageRepository: fakeLanguages(),
        wordRepository: words,
        categoryRepository: FakeCategoryRepository(),
        emojiCatalog: FakeEmojiCatalog(),
        wordQueue: queue,
      ),
    );
    await tester.pumpAndSettle();
    return queue;
  }

  testWidgets('a paused queue shows why and can be retried', (tester) async {
    final queue = await openWithQueue(tester);
    expect(find.byType(MaterialBanner), findsNothing);

    queue.pauses.add(StepError.rateLimited);
    await tester.pumpAndSettle();
    expect(
      find.text('Words could not be completed. The request limit is reached.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Retry'));
    expect(queue.resumeCount, 1);

    queue.pauses.add(null);
    await tester.pumpAndSettle();
    expect(find.byType(MaterialBanner), findsNothing);
  });

  testWidgets('a missing key asks for one and opens settings', (tester) async {
    final queue = await openWithQueue(tester);

    queue.pauses.add(StepError.missingKey);
    await tester.pumpAndSettle();
    expect(find.text('Set up AI to finish your words.'), findsOneWidget);

    await tester.tap(find.text('Open settings'));
    await tester.pumpAndSettle();
    expect(find.text('Google Gemini'), findsOneWidget);
  });

  testWidgets('tells that a removed word was already saved', (tester) async {
    final queue = await openWithQueue(tester);

    queue.duplicateLemmas.add('run');
    await tester.pumpAndSettle();

    expect(find.text('“run” is already in your dictionary.'), findsOneWidget);
  });

  testWidgets('returning to the app wakes the queue', (tester) async {
    final queue = await openWithQueue(tester);

    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pump();

    expect(queue.wakeCount, 1);
  });
}
