import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/domain/models/category.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/pipeline.dart';
import 'package:lexicon/domain/models/word.dart';
import 'package:lexicon/ui/lexicon_app.dart';
import 'package:lexicon/ui/words/view_models/words_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/fakes.dart';
import '../../../testing/sample_words.dart';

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

  Future<void> openApp(WidgetTester tester, FakeWordRepository words) async {
    await tester.pumpWidget(
      LexiconApp(
        authRepository: fakeAuthRepository(),
        reviews: fakeReviews(),
        reminders: fakeReminders(),
        gapPreparation: fakePreparation(),
        practice: fakePractice(),
        textTranslator: FakeTextTranslator(),
        contextRepository: FakeContextRepository(),
        settingsRepository: fakeSettings(),
        languageRepository: fakeLanguages(),
        wordRepository: words,
        categoryRepository: FakeCategoryRepository(),
        wordQueue: FakeWordQueue(words),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('scrolling to the end loads the older words', (tester) async {
    await openApp(tester, FakeWordRepository(numberedWords(70)));

    for (var swipe = 0; swipe < 30; swipe++) {
      await tester.drag(find.byType(ListView), const Offset(0, -500));
      await tester.pumpAndSettle();
    }

    final list = tester.widget<ListView>(find.byType(ListView));
    expect(list.childrenDelegate.estimatedChildCount, 70);
  });

  testWidgets('an empty library hints at the add button', (tester) async {
    await openApp(tester, FakeWordRepository());

    expect(find.text('Tap + to add your first word.'), findsOneWidget);
  });

  testWidgets('lists words in order with their previews', (tester) async {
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
        contextRepository: FakeContextRepository(),
        settingsRepository: fakeSettings(),
        languageRepository: fakeLanguages(),
        wordRepository: words,
        categoryRepository: FakeCategoryRepository(),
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
      find.text('Words could not be completed. The free limit is reached.'),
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
    expect(
      find.text('Add a Gemini API key to finish your words.'),
      findsOneWidget,
    );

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
