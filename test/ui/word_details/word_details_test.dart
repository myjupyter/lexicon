import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/data/repositories/word_repository.dart';
import 'package:lexicon/domain/models/gender.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/part_of_speech.dart';
import 'package:lexicon/domain/models/pipeline.dart';
import 'package:lexicon/domain/models/word.dart';
import 'package:lexicon/domain/models/word_group.dart';
import 'package:lexicon/domain/use_cases/word_queue.dart';
import 'package:lexicon/ui/core/empty_state.dart';
import 'package:lexicon/ui/core/score_ring.dart';
import 'package:lexicon/ui/lexicon_app.dart';
import 'package:lexicon/ui/word_details/view_models/word_details_bloc.dart';
import 'package:lexicon/ui/word_details/widgets/details_block.dart';
import 'package:lexicon/ui/word_details/widgets/view_switch.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/fakes.dart';
import '../../../testing/sample_words.dart';

void main() {
  blocTest(
    'WordDetailsBloc loads the word',
    build: () {
      final words = FakeWordRepository([russianRun()]);
      return WordDetailsBloc(
        words: words,
        queue: FakeWordQueue(words),
        wordId: 'run-id',
      );
    },
    act: (bloc) => bloc.add(const WordDetailsRequested()),
    expect: () => [WordDetailsLoaded(russianRun())],
  );

  blocTest(
    'WordDetailsBloc reports a missing word',
    build: () => WordDetailsBloc(
      words: FakeWordRepository(),
      queue: FakeWordQueue(),
      wordId: 'run-id',
    ),
    act: (bloc) => bloc.add(const WordDetailsRequested()),
    expect: () => [const WordDetailsMissing()],
  );

  Future<void> openWord(WidgetTester tester, String lemma) async {
    final words = FakeWordRepository([englishReceive(), russianRun()]);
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
    await tester.tap(find.textContaining('$lemma  /'));
    await tester.pumpAndSettle();
  }

  Future<FakeWordQueue> openUnfinished(
    WidgetTester tester,
    SavedWord saved,
  ) async {
    final words = FakeWordRepository([saved, englishReceive()]);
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
    await tester.tap(find.textContaining(saved.word.headword));
    await tester.pumpAndSettle();
    return queue;
  }

  testWidgets('shows a full card with translations', (tester) async {
    await openWord(tester, 'run');

    for (final text in [
      'run',
      '/rʌn/',
      'Entered as “ran”',
      'Verb',
      'US',
      'бежать, бегать',
      'Быстро двигаться на ногах.',
      'Grammar',
      'run – ran – run',
      'I run every morning.',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    final translation = find.text('Я бегаю каждое утро.');
    final colors = Theme.of(tester.element(translation)).colorScheme;
    expect(
      tester.widget<Text>(translation).style?.color,
      colors.onSurfaceVariant,
    );
  });

  Future<void> openFrench(WidgetTester tester, SavedWord saved) async {
    final words = FakeWordRepository([saved]);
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
        languageRepository: fakeLanguages([Language.fr]),
        wordRepository: words,
        categoryRepository: FakeCategoryRepository(),
        emojiCatalog: FakeEmojiCatalog(),
        wordQueue: FakeWordQueue(words),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining(saved.word.headword));
    await tester.pumpAndSettle();
  }

  testWidgets('labels a French transcription with its accent', (tester) async {
    await openFrench(tester, frenchWord());

    expect(find.text('FR'), findsOneWidget);
    expect(find.text('US'), findsNothing);
  });

  testWidgets('names the language a word does not belong to', (tester) async {
    await openFrench(
      tester,
      frenchWord(
        run: runState(
          PipelineStatus.needsInput,
          error: StepError.wrongLanguage,
        ),
      ),
    );

    expect(find.text('This is not a French word'), findsOneWidget);
  });

  testWidgets('opens a French word saved as a phrasal verb', (tester) async {
    final saved = frenchWord();
    final group = saved.word.groups.single;
    await openFrench(
      tester,
      SavedWord(
        word: saved.word.copyWith(
          groups: [
            WordGroup(
              partOfSpeech: PartOfSpeech.phrasalVerb,
              transcription: group.transcription,
              senses: group.senses,
            ),
          ],
        ),
      ),
    );

    expect(find.text('Phrasal verb'), findsOneWidget);
    expect(find.text('бежать, бегать'), findsOneWidget);
  });

  testWidgets('collapses each of several senses', (tester) async {
    await openUnfinished(tester, twoSenseRun());

    expect(find.byIcon(Icons.expand_more), findsNWidgets(2));
    expect(find.byIcon(Icons.expand_less), findsNothing);
    expect(find.text('бежать, бегать'), findsOneWidget);
    expect(find.text('управлять'), findsOneWidget);
    expect(find.text('I run every morning.'), findsOneWidget);
    expect(find.text('They run a small shop.'), findsOneWidget);
    for (final hidden in [
      'Быстро двигаться на ногах.',
      'Grammar',
      'Я бегаю каждое утро.',
      'She ran to the bus.',
    ]) {
      expect(find.text(hidden), findsNothing, reason: hidden);
    }
  });

  testWidgets('mutes the example of a collapsed sense', (tester) async {
    await openUnfinished(tester, twoSenseRun());
    final example = find.text('I run every morning.');
    final colors = Theme.of(tester.element(example)).colorScheme;
    Color? color() => tester.widget<Text>(example).style?.color;
    expect(color(), colors.onSurfaceVariant);

    await tester.tap(find.text('бежать, бегать'));
    await tester.pumpAndSettle();

    expect(color(), isNot(colors.onSurfaceVariant));
  });

  testWidgets('expands and collapses one sense', (tester) async {
    await openUnfinished(tester, twoSenseRun());

    await tester.tap(find.text('бежать, бегать'));
    await tester.pumpAndSettle();
    for (final shown in [
      'Быстро двигаться на ногах.',
      'run – ran – run',
      'Я бегаю каждое утро.',
      'She ran to the bus.',
      'Она побежала к автобусу.',
    ]) {
      expect(find.text(shown), findsOneWidget, reason: shown);
    }
    expect(find.text('Руководить работой.'), findsNothing);
    expect(find.byIcon(Icons.expand_less), findsOneWidget);
    expect(find.byIcon(Icons.expand_more), findsOneWidget);

    await tester.tap(find.byIcon(Icons.expand_less));
    await tester.pumpAndSettle();
    expect(find.text('Быстро двигаться на ногах.'), findsNothing);
    expect(find.text('She ran to the bus.'), findsNothing);
  });

  testWidgets('shows the meaning of a sense without translations', (
    tester,
  ) async {
    final group = englishReceive().word.groups.single;
    final sense = group.senses!.single;
    await openUnfinished(
      tester,
      SavedWord(
        word: russianRun().word.copyWith(
          groups: [
            group.withSenses([sense, manageSense]),
          ],
        ),
      ),
    );

    expect(find.text(sense.meaning), findsOneWidget);
    expect(find.text('I received a letter.'), findsOneWidget);
    expect(find.text('Did you receive my email?'), findsNothing);

    await tester.tap(find.text(sense.meaning));
    await tester.pumpAndSettle();
    expect(find.text(sense.meaning), findsOneWidget);
    expect(find.text('Did you receive my email?'), findsOneWidget);
  });

  Future<void> selectTab(WidgetTester tester, String label) async {
    await tester.tap(find.widgetWithText(Tab, label));
    await tester.pumpAndSettle();
  }

  testWidgets('switches between parts of speech', (tester) async {
    await openUnfinished(tester, verbAndNounRun());
    expect(find.text('управлять'), findsOneWidget);
    expect(find.text('пробежка'), findsNothing);

    await selectTab(tester, 'Noun');

    expect(find.text('пробежка'), findsOneWidget);
    expect(find.text('Бег ради здоровья.'), findsOneWidget);
    expect(find.text('управлять'), findsNothing);
  });

  testWidgets('tells the same part of speech apart by transcription', (
    tester,
  ) async {
    const transcriptions = ['/ˈrɛkərd/', '/rɪˈkɔrd/'];
    await openUnfinished(
      tester,
      SavedWord(
        word: russianRun().word.copyWith(
          groups: [
            for (final transcription in transcriptions)
              WordGroup(
                partOfSpeech: PartOfSpeech.noun,
                transcription: transcription,
                senses: const [runSense],
              ),
          ],
        ),
      ),
    );

    for (final transcription in transcriptions) {
      expect(find.widgetWithText(Tab, 'Noun $transcription'), findsOneWidget);
    }
  });

  void useWindow(WidgetTester tester, double width, {double height = 700}) {
    tester.view.physicalSize = Size(width, height);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  testWidgets('centres the card in a wide window', (tester) async {
    useWindow(tester, 1280, height: 300);
    await openWord(tester, 'run');

    final card = tester.getRect(find.byType(Card).first);
    expect(card.width, 728);
    expect(card.center.dx, 640);
    expect(tester.getRect(find.byTooltip('More')).right, greaterThan(1200));

    final entered = find.text('Entered as “ran”');
    final before = tester.getTopLeft(entered);
    await tester.dragFrom(const Offset(100, 250), const Offset(0, -100));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(entered).dy, lessThan(before.dy));
  });

  testWidgets('fills a phone window with the card', (tester) async {
    useWindow(tester, 390);
    await openWord(tester, 'run');

    final card = tester.getRect(find.byType(Card).first);
    expect(card.left, 16);
    expect(card.right, 374);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows the headword in the app bar while scrolled past it', (
    tester,
  ) async {
    useWindow(tester, 390, height: 300);
    await openWord(tester, 'run');
    final inBar = find.descendant(
      of: find.byType(AppBar),
      matching: find.text('run'),
    );
    Color? barColor() =>
        tester.widget<AppBar>(find.byType(AppBar)).backgroundColor;
    final colors = Theme.of(tester.element(find.byType(AppBar))).colorScheme;
    expect(inBar, findsNothing);
    expect(barColor(), colors.surface);

    await tester.drag(find.text('US'), const Offset(0, -200));
    await tester.pumpAndSettle();
    expect(inBar, findsOneWidget);
    expect(barColor(), colors.secondaryContainer);

    await tester.dragFrom(const Offset(8, 100), const Offset(0, 500));
    await tester.pumpAndSettle();
    expect(inBar, findsNothing);
    expect(barColor(), colors.surface);
  });

  testWidgets('names a single part of speech without tabs', (tester) async {
    await openWord(tester, 'run');

    expect(find.text('Verb'), findsOneWidget);
    expect(find.byType(TabBar), findsNothing);
  });

  testWidgets('keeps expanded senses across tabs until the card is closed', (
    tester,
  ) async {
    final queue = await openUnfinished(
      tester,
      verbAndNounRun(run: runState(PipelineStatus.pending)),
    );
    await tester.ensureVisible(find.text('управлять'));
    await tester.tap(find.text('управлять'));
    await tester.pump();

    await tester.ensureVisible(find.text('Noun'));
    await selectTab(tester, 'Noun');
    queue.repository.replace(verbAndNounRun());
    await tester.pumpAndSettle();
    expect(find.text('пробежка'), findsOneWidget);
    expect(find.text('Waiting'), findsNothing);

    await selectTab(tester, 'Verb');
    expect(find.text('Руководить работой.'), findsOneWidget);

    await selectTab(tester, 'Noun');
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('run  /'));
    await tester.pumpAndSettle();

    expect(find.text('управлять'), findsOneWidget);
    expect(find.text('Руководить работой.'), findsNothing);
  });

  testWidgets('hides the parts a word does not have', (tester) async {
    await openWord(tester, 'receive');

    expect(find.text('I received a letter.'), findsOneWidget);
    expect(find.text('Grammar'), findsNothing);
    expect(find.textContaining('Entered as'), findsNothing);
  });

  Future<void> answerDeletion(WidgetTester tester, String answer) async {
    await openWord(tester, 'run');
    await tester.tap(find.byTooltip('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete word'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(answer));
    await tester.pumpAndSettle();
  }

  testWidgets('confirming deletion returns to the list without the word', (
    tester,
  ) async {
    await answerDeletion(tester, 'Delete');

    expect(find.byType(FloatingActionButton), findsOneWidget);
    expect(find.textContaining('run  /'), findsNothing);
    expect(find.textContaining('receive  /'), findsOneWidget);
  });

  testWidgets('cancelling deletion keeps the word', (tester) async {
    await answerDeletion(tester, 'Cancel');
    expect(find.text('Entered as “ran”'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.textContaining('run  /'), findsOneWidget);
  });

  testWidgets('shows the empty state once the word is gone', (tester) async {
    await openWord(tester, 'run');
    final words = tester
        .element(find.byType(Scaffold).last)
        .read<WordRepository>();

    await words.delete(detailedRun().word.id);
    await tester.pumpAndSettle();

    expect(
      find.widgetWithText(EmptyState, 'This word is no longer saved.'),
      findsOneWidget,
    );
  });

  testWidgets('refills a word after confirmation', (tester) async {
    final queue = await openUnfinished(tester, russianRun());

    await tester.tap(find.byTooltip('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Refill with AI'));
    await tester.pumpAndSettle();
    expect(queue.refilled, isEmpty);
    await tester.tap(find.text('Refill'));
    await tester.pumpAndSettle();

    expect(queue.refilled, [russianRun().word.id]);
  });

  testWidgets('asks to delete with a destructive button', (tester) async {
    await openWord(tester, 'run');
    await tester.tap(find.byTooltip('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete word'));
    await tester.pumpAndSettle();

    expect(
      find.text('The word will be removed with all its meanings.'),
      findsOneWidget,
    );
    final delete = find.widgetWithText(FilledButton, 'Delete');
    final colors = Theme.of(tester.element(delete)).colorScheme;
    expect(
      tester.widget<FilledButton>(delete).style?.backgroundColor?.resolve({}),
      colors.error,
    );
  });

  testWidgets('shows filled groups and the state of the others', (
    tester,
  ) async {
    final queue = await openUnfinished(
      tester,
      partlyFilledRecord(
        runState(PipelineStatus.failed, error: StepError.invalidOutput),
      ),
    );
    const failure = 'Failed · The model returned an invalid response';

    expect(find.text('/ˈrɛkərd/'), findsWidgets);
    expect(find.text('/rɪˈkɔrd/'), findsNothing);
    expect(find.text('Быстро двигаться на ногах.'), findsOneWidget);
    expect(find.text(failure), findsOneWidget);

    await tester.tap(find.widgetWithText(Tab, 'Verb'));
    await tester.pumpAndSettle();
    expect(find.text('/rɪˈkɔrd/'), findsOneWidget);
    expect(find.text('Быстро двигаться на ногах.'), findsNothing);
    expect(find.text(failure), findsNWidgets(2));

    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(queue.retriedIds, ['run-id']);
  });

  testWidgets('offers the suggestion and deletion for a misspelled word', (
    tester,
  ) async {
    final queue = await openUnfinished(
      tester,
      unfilledWord(
        runState(
          PipelineStatus.needsInput,
          error: StepError.misspelled,
          suggestion: 'receipt',
        ),
      ),
    );

    expect(find.text('Retry'), findsNothing);
    await tester.tap(find.text('Use “receipt”'));
    await tester.pump();
    expect(queue.acceptedIds, ['run-id']);

    await tester.tap(find.byTooltip('More'));

    await tester.pumpAndSettle();

    await tester.tap(find.text('Delete word'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(queue.repository.words, [englishReceive()]);
  });

  testWidgets('an invalid key leads to settings', (tester) async {
    await openUnfinished(
      tester,
      unfilledWord(
        runState(PipelineStatus.pending, error: StepError.invalidKey),
      ),
    );

    await tester.tap(find.text('Open settings'));
    await tester.pumpAndSettle();

    expect(find.text('Google Gemini'), findsOneWidget);
  });

  testWidgets('an unavailable model leads to settings', (tester) async {
    await openUnfinished(
      tester,
      unfilledWord(
        runState(PipelineStatus.pending, error: StepError.modelUnavailable),
      ),
    );

    expect(
      find.text('Waiting · The chosen model is unavailable'),
      findsOneWidget,
    );
    expect(find.text('Open settings'), findsOneWidget);
  });

  blocTest(
    'accepting an already saved suggestion moves to that word',
    build: () {
      final words = FakeWordRepository([russianRun()]);
      final queue = FakeWordQueue(words);
      queue.onAccept = (wordId) async {
        await words.delete(wordId);
        return 'receive-id';
      };
      return WordDetailsBloc(words: words, queue: queue, wordId: 'run-id');
    },
    act: (bloc) async {
      bloc.add(const WordDetailsRequested());
      await pumpEventQueue();
      bloc.add(const WordSuggestionAccepted());
    },
    expect: () => [
      WordDetailsLoaded(russianRun()),
      const WordDetailsReplaced('receive-id'),
    ],
  );

  Future<FakeWordQueue> openAmbiguous(
    WidgetTester tester, {
    ChoiceOutcome? outcome,
  }) async {
    final words = FakeWordRepository([ambiguousTour()]);
    final queue = FakeWordQueue(words);
    if (outcome != null) queue.onChoose = (_) async => outcome;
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
        languageRepository: fakeLanguages([Language.fr]),
        wordRepository: words,
        categoryRepository: FakeCategoryRepository(),
        emojiCatalog: FakeEmojiCatalog(),
        wordQueue: queue,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Choose which word you meant'), findsOneWidget);
    await tester.tap(find.text('tour'));
    await tester.pumpAndSettle();
    return queue;
  }

  FilledButton confirmButton(WidgetTester tester) =>
      tester.widget(find.widgetWithText(FilledButton, 'Add selected'));

  testWidgets('lists the variants and confirms the selected ones', (
    tester,
  ) async {
    final queue = await openAmbiguous(tester);

    expect(find.text('поворот\nNoun (masculine)'), findsOneWidget);
    expect(find.text('башня\nNoun (feminine)'), findsOneWidget);
    expect(confirmButton(tester).onPressed, isNull);

    await tester.tap(find.byType(CheckboxListTile).first);
    await tester.tap(find.byType(CheckboxListTile).last);
    await tester.pump();
    await tester.tap(find.text('Add selected'));
    await tester.pump();

    expect(queue.choices, [
      [turnVariant, towerVariant],
    ]);
  });

  testWidgets('cannot confirm once everything is unselected', (tester) async {
    await openAmbiguous(tester);

    await tester.tap(find.byType(CheckboxListTile).first);
    await tester.pump();
    expect(confirmButton(tester).onPressed, isNotNull);

    await tester.tap(find.byType(CheckboxListTile).first);
    await tester.pump();
    expect(confirmButton(tester).onPressed, isNull);
  });

  testWidgets('says which chosen words were already saved', (tester) async {
    await openAmbiguous(
      tester,
      outcome: const ChoiceOutcome('run-id', alreadySaved: ['tour']),
    );

    await tester.tap(find.byType(CheckboxListTile).first);
    await tester.pump();
    await tester.tap(find.text('Add selected'));
    await tester.pumpAndSettle();

    expect(find.text('“tour” is already in your dictionary.'), findsOneWidget);
  });

  blocTest(
    'choosing only saved words moves to a saved one',
    build: () {
      final words = FakeWordRepository([ambiguousTour()]);
      final queue = FakeWordQueue(words);
      queue.onChoose = (wordId) async {
        await words.delete(wordId);
        return const ChoiceOutcome('tour-id', alreadySaved: ['tour']);
      };
      return WordDetailsBloc(words: words, queue: queue, wordId: 'run-id');
    },
    act: (bloc) async {
      bloc.add(const WordDetailsRequested());
      await pumpEventQueue();
      bloc.add(const WordVariantsChosen([turnVariant]));
    },
    expect: () => [
      WordDetailsLoaded(ambiguousTour()),
      const WordDetailsReplaced('tour-id', alreadySaved: ['tour']),
    ],
  );

  WordGroup tourGroup(Gender? gender, String hint) => WordGroup(
    partOfSpeech: PartOfSpeech.noun,
    transcription: '/tuʁ/',
    gender: gender,
    hint: hint,
    senses: const [runSense],
  );

  for (final (name, groups, tabs) in [
    (
      'gender',
      [tourGroup(Gender.masculine, 'a'), tourGroup(Gender.feminine, 'b')],
      ['Noun /tuʁ/ · masculine', 'Noun /tuʁ/ · feminine'],
    ),
    (
      'hint',
      [tourGroup(null, 'лежать'), tourGroup(null, 'лгать')],
      ['Noun /tuʁ/ · лежать', 'Noun /tuʁ/ · лгать'],
    ),
  ]) {
    testWidgets('tells groups that sound alike apart by $name', (tester) async {
      await openUnfinished(
        tester,
        SavedWord(word: russianRun().word.copyWith(groups: groups)),
      );

      for (final tab in tabs) {
        expect(find.widgetWithText(Tab, tab), findsOneWidget, reason: tab);
      }
    });
  }

  testWidgets('shows the gender of a noun group', (tester) async {
    await openFrench(
      tester,
      SavedWord(
        word: frenchWord().word.copyWith(
          groups: [tourGroup(Gender.feminine, 'башня')],
        ),
      ),
    );

    expect(find.text('feminine'), findsOneWidget);
  });

  testWidgets('offers the other variant of the card to be added', (
    tester,
  ) async {
    final queue = await openUnfinished(
      tester,
      SavedWord(word: russianRun().word.copyWith(variants: [towerVariant])),
    );
    expect(find.text('Also spelled this way'), findsOneWidget);
    expect(find.text('башня\nNoun (feminine)'), findsOneWidget);

    await tester.ensureVisible(find.text('Add'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add'));
    await tester.pump();

    expect(queue.addedVariants, [towerVariant]);
  });

  Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('switches between translations and details', (tester) async {
    await openUnfinished(tester, detailedRun());

    expect(find.text('бежать, бегать'), findsOneWidget);
    expect(find.byType(DetailsBlock), findsNothing);

    await tapAndSettle(tester, find.text('Details'));

    for (final text in [
      'irregular · transitive and intransitive',
      '/ræn/',
      'He ran home.',
      'Он побежал домой.',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(find.text('ran'), findsNWidgets(2));
    expect(find.text('бежать, бегать'), findsNothing);

    await tapAndSettle(tester, find.text('Translations'));

    expect(find.text('бежать, бегать'), findsOneWidget);
  });

  testWidgets('keeps the details view for the next group', (tester) async {
    await openUnfinished(tester, detailedRun());
    await tapAndSettle(tester, find.text('Details'));

    await tapAndSettle(tester, find.widgetWithText(Tab, 'Noun'));

    expect(find.text('countable'), findsOneWidget);
    expect(find.text('runs'), findsOneWidget);
    expect(find.text('ran'), findsNothing);
  });

  testWidgets('offers no switch for a word saved without details', (
    tester,
  ) async {
    await openUnfinished(tester, verbAndNounRun());

    expect(find.byType(ViewSwitch), findsNothing);
  });

  testWidgets('shows that details are waiting', (tester) async {
    await openUnfinished(
      tester,
      detailedRun(
        verb: null,
        noun: null,
        run: runState(PipelineStatus.pending, error: StepError.network),
      ),
    );
    await tapAndSettle(tester, find.text('Details'));

    expect(
      find.text('Forms · Waiting · Needs an internet connection'),
      findsOneWidget,
    );

    await tapAndSettle(tester, find.widgetWithText(Tab, 'Noun'));

    expect(find.text('Forms · Waiting'), findsOneWidget);
  });

  testWidgets('keeps the meanings when details fail', (tester) async {
    final queue = await openUnfinished(
      tester,
      detailedRun(
        verb: null,
        run: runState(PipelineStatus.failed, error: StepError.invalidOutput),
      ),
    );

    expect(find.text('бежать, бегать'), findsOneWidget);

    await tapAndSettle(tester, find.text('Retry'));
    await tapAndSettle(tester, find.text('Details'));

    expect(queue.retriedIds, ['run-id']);
    expect(
      find.text('Forms · Failed · The model returned an invalid response'),
      findsOneWidget,
    );
  });
  group('learning marks', () {
    SavedWord oneOfThreeMarked() {
      final saved = verbAndNounRun();
      final [verb, noun] = saved.word.groups;
      return SavedWord(
        word: saved.word.copyWith(
          groups: [
            verb.withSenses([marked(verb.senses!.first), verb.senses!.last]),
            noun,
          ],
        ),
      );
    }

    testWidgets('counts the marked meanings of a part of speech', (
      tester,
    ) async {
      await openUnfinished(tester, oneOfThreeMarked());

      expect(find.text('Learning 1 of 2 meanings'), findsOneWidget);
      expect(find.text('Learning'), findsOneWidget);
      expect(find.text('Learn'), findsOneWidget);

      await tester.tap(find.text('Noun'));
      await tester.pumpAndSettle();

      expect(find.text('Learning 0 of 1 meaning'), findsOneWidget);
    });

    testWidgets('shows a ring on the word and its marked meaning', (
      tester,
    ) async {
      await openUnfinished(tester, oneOfThreeMarked());

      expect(find.byType(ScoreRing), findsNWidgets(2));
    });

    testWidgets('shows no ring without marked meanings', (tester) async {
      await openUnfinished(tester, verbAndNounRun());

      expect(find.byType(ScoreRing), findsNothing);
    });

    testWidgets('marks and unmarks a meaning', (tester) async {
      await openUnfinished(tester, oneOfThreeMarked());

      await tester.ensureVisible(find.text('Learn'));
      await tester.tap(find.text('Learn'));
      await tester.pumpAndSettle();
      expect(find.text('Learning 2 of 2 meanings'), findsOneWidget);

      await tester.tap(find.text('Learning').first);
      await tester.pumpAndSettle();
      expect(find.text('Learning 1 of 2 meanings'), findsOneWidget);
    });

    testWidgets('keeps the only marked meaning', (tester) async {
      await openUnfinished(tester, oneOfThreeMarked());

      await tester.tap(find.text('Learning'));
      await tester.pumpAndSettle();

      expect(find.text('Learning 1 of 2 meanings'), findsOneWidget);
    });
  });
  testWidgets('names the model that filled the card', (tester) async {
    final saved = russianRun();

    await openUnfinished(
      tester,
      SavedWord(word: saved.word.copyWith(filledBy: 'gpt-4o-mini')),
    );

    expect(find.text('AI · gpt-4o-mini'), findsOneWidget);
    expect(find.text('Added manually'), findsNothing);
  });

  testWidgets('says a card no model filled was added manually', (tester) async {
    await openUnfinished(tester, russianRun());

    expect(find.text('Added manually'), findsOneWidget);
  });
}
