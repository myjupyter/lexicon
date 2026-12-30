import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/domain/models/conjugation.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/part_of_speech.dart';
import 'package:lexicon/domain/models/pipeline.dart';
import 'package:lexicon/domain/models/word.dart';
import 'package:lexicon/domain/models/word_group.dart';
import 'package:lexicon/ui/core/empty_state.dart';
import 'package:lexicon/ui/core/page_column.dart';
import 'package:lexicon/ui/lexicon_app.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/chip_look.dart';
import '../../../testing/fakes.dart';
import '../../../testing/sample_words.dart';

SavedWord verb(
  String lemma, {
  Language language = Language.en,
  GroupDetails? details,
  Map<String, List<WordForm>>? conjugation,
  PartOfSpeech partOfSpeech = PartOfSpeech.verb,
  PipelineRun? run,
}) => SavedWord(
  word: Word(
    id: 'verb-id',
    enteredWord: lemma,
    lemma: lemma,
    studiedLanguage: language,
    nativeLanguage: Language.ru,
    groups: [
      WordGroup(
        partOfSpeech: partOfSpeech,
        transcription: '/x/',
        senses: const [runSense],
        details: details,
        conjugation: conjugation,
      ),
    ],
    modelId: 'test-model',
    createdAt: DateTime(2026),
  ),
  run: run,
);

GroupDetails englishDetails({String type = 'irregular'}) => GroupDetails(
  attributes: {'type': type},
  forms: const {
    'past': WordForm(text: 'went'),
    'past_participle': WordForm(text: 'gone'),
    'third_person': WordForm(text: 'goes'),
    'ing': WordForm(text: 'going'),
  },
);

const frenchDetails = GroupDetails(
  attributes: {'auxiliary': 'avoir', 'pronominal': 'no'},
  forms: {'past_participle': WordForm(text: 'aimé')},
);

const presentOfAimer = {
  'present': [
    WordForm(text: 'j\'aime', transcription: '/ʒɛm/'),
    WordForm(text: 'tu aimes', transcription: '/ty ɛm/'),
    absentForm,
    absentForm,
    absentForm,
    absentForm,
  ],
};

void main() {
  late FakeWordRepository words;
  late FakeWordQueue queue;

  Future<void> openWord(WidgetTester tester, SavedWord saved) async {
    words = FakeWordRepository([saved]);
    queue = FakeWordQueue(words);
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
        languageRepository: fakeLanguages([saved.word.studiedLanguage]),
        wordRepository: words,
        categoryRepository: FakeCategoryRepository(),
        emojiCatalog: FakeEmojiCatalog(),
        wordQueue: queue,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining(saved.word.headword));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> openConjugation(WidgetTester tester, SavedWord saved) async {
    await openWord(tester, saved);
    await tester.tap(find.text('Conjugation'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('shows the empty state once the word is gone', (tester) async {
    await openConjugation(tester, verb('go', details: englishDetails()));

    await words.delete(words.words.single.word.id);
    await tester.pumpAndSettle();

    expect(
      find.widgetWithText(
        EmptyState,
        'This conjugation is no longer available.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('offers conjugation for a verb with forms', (tester) async {
    await openWord(tester, verb('go', details: englishDetails()));

    expect(find.text('Conjugation'), findsOneWidget);
    expect(queue.requestedConjugations, isEmpty);
  });

  testWidgets('shows the labels instead of details for such a verb', (
    tester,
  ) async {
    await openWord(tester, verb('go', details: englishDetails()));

    expect(find.text('irregular'), findsOneWidget);
    expect(find.text('Details'), findsNothing);
  });

  testWidgets('offers conjugation for a phrasal verb', (tester) async {
    await openConjugation(
      tester,
      verb(
        'go on',
        partOfSpeech: PartOfSpeech.phrasalVerb,
        details: englishDetails(),
      ),
    );

    expect(find.byType(Table), findsOneWidget);
  });

  testWidgets('offers no conjugation for a modal verb', (tester) async {
    await openWord(
      tester,
      verb('must', details: englishDetails(type: 'modal')),
    );

    expect(find.text('Conjugation'), findsNothing);
    expect(find.text('Details'), findsOneWidget);
  });

  testWidgets('offers no conjugation without details', (tester) async {
    await openWord(tester, verb('go'));

    expect(find.text('Conjugation'), findsNothing);
  });

  void expectShown(List<String> texts) {
    for (final text in texts) {
      expect(find.text(text), findsAtLeastNWidgets(1), reason: text);
    }
  }

  testWidgets('shows English tenses in a tab for each time', (tester) async {
    await openConjugation(tester, verb('go', details: englishDetails()));

    expectShown(['Present', 'Past', 'Future', 'Conditional']);
    expectShown(['goes', 'is going']);
    expect(find.text('has gone'), findsNothing);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Perfect · Continuous'));
    await tester.pumpAndSettle();
    expectShown(['has gone', 'has been going']);

    await tester.tap(find.widgetWithText(Tab, 'Past'));
    await tester.pumpAndSettle();
    expectShown(['went', 'was going']);
  });

  testWidgets('fits a tense table on a phone without scrolling', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await openConjugation(tester, verb('go', details: englishDetails()));

    final page = tester.state<ScrollableState>(
      find.descendant(
        of: find.byType(TabBarView),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Scrollable &&
              widget.axisDirection == AxisDirection.down,
        ),
      ),
    );

    expect(page.position.maxScrollExtent, 0);
  });

  testWidgets('marks the chosen aspect and divides rows only', (tester) async {
    await openConjugation(tester, verb('go', details: englishDetails()));

    ChoiceChip chip(String label) =>
        tester.widget(find.widgetWithText(ChoiceChip, label));
    expect(chip('Simple · Continuous').selected, isTrue);
    expect(chip('Perfect · Continuous').selected, isFalse);
    expectSharedChipLook(tester, 'Simple · Continuous', selected: true);
    expectSharedChipLook(tester, 'Perfect · Continuous', selected: false);
    final border = tester.widget<Table>(find.byType(Table)).border!;
    expect(border.verticalInside, BorderSide.none);
    expect(border.top, BorderSide.none);
  });

  testWidgets('centres a column in a wide window', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await openConjugation(tester, verb('go', details: englishDetails()));

    for (final finder in [find.byType(TabBar), find.byType(Table)]) {
      final rect = tester.getRect(finder);
      expect(rect.width, 728);
      expect(rect.center.dx, 640);
    }
  });

  testWidgets('centres the column while a conjugation is pending', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await openConjugation(
      tester,
      verb(
        'aimer',
        language: Language.fr,
        details: frenchDetails,
        run: runState(PipelineStatus.running, wordId: 'verb-id'),
      ),
    );

    expect(tester.getSize(find.byType(PageColumn)).width, 1280);
    expect(tester.getRect(find.byType(LinearProgressIndicator)).left, 292);
  });

  testWidgets('shows a saved French conjugation as a table', (tester) async {
    await openConjugation(
      tester,
      verb(
        'aimer',
        language: Language.fr,
        details: frenchDetails,
        conjugation: presentOfAimer,
      ),
    );

    expect(find.byType(Table), findsOneWidget);
    expectShown([
      'Indicative',
      'Présent',
      'j\'aime',
      'Passé composé',
      'j\'ai aimé',
      'je',
      'tu',
      'aimes',
      '/ʒɛm/',
      '/ty ɛm/',
    ]);
  });

  testWidgets('shows progress until a French conjugation arrives', (
    tester,
  ) async {
    await openConjugation(
      tester,
      verb(
        'aimer',
        language: Language.fr,
        details: frenchDetails,
        run: runState(PipelineStatus.running, wordId: 'verb-id'),
      ),
    );

    expect(queue.requestedConjugations, [('verb-id', 0)]);
    expect(find.text('In progress'), findsOneWidget);

    words.replace(
      verb(
        'aimer',
        language: Language.fr,
        details: frenchDetails,
        conjugation: presentOfAimer,
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('j\'aime'), findsOneWidget);
    expect(find.text('In progress'), findsNothing);
  });

  testWidgets('offers Retry after a failed conjugation', (tester) async {
    await openConjugation(
      tester,
      verb(
        'aimer',
        language: Language.fr,
        details: frenchDetails,
        run: runState(
          PipelineStatus.failed,
          wordId: 'verb-id',
          error: StepError.invalidOutput,
        ),
      ),
    );

    expect(
      find.text('Failed · The model returned an invalid response'),
      findsOneWidget,
    );

    await tester.tap(find.text('Retry'));

    expect(queue.retriedConjugationIds, ['verb-id']);
  });

  testWidgets('says that a conjugation waits for a connection', (tester) async {
    await openConjugation(
      tester,
      verb(
        'aimer',
        language: Language.fr,
        details: frenchDetails,
        run: runState(
          PipelineStatus.pending,
          wordId: 'verb-id',
          error: StepError.network,
        ),
      ),
    );

    expect(find.text('Waiting · Needs an internet connection'), findsOneWidget);
  });
}
