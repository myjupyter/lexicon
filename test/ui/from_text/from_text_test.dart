import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon/data/repositories/draft_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/data/repositories/settings_repository.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/pipeline.dart';
import 'package:lexicon/domain/models/text_draft.dart';
import 'package:lexicon/domain/use_cases/context/text_translator.dart';
import 'package:lexicon/domain/use_cases/word_queue.dart';
import 'package:lexicon/ui/add_word/widgets/add_word_window.dart';
import 'package:lexicon/ui/core/theme.dart';
import 'package:lexicon/ui/from_text/view_models/from_text_bloc.dart';
import 'package:lexicon/ui/from_text/widgets/selectable_words.dart';
import 'package:lexicon/ui/from_text/widgets/selection_panel.dart';
import 'package:lexicon/ui/from_text/widgets/selection_step.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/chip_look.dart';
import '../../../testing/fakes.dart';
import '../../../testing/window.dart';

const sentence = 'He gave it up.';

void main() {
  late FakeWordQueue queue;
  late FakeTextTranslator translator;
  late DraftRepository drafts;

  setUp(() {
    drafts = fakeDrafts();
    queue = FakeWordQueue();
    translator = FakeTextTranslator();
  });

  group('FromTextBloc', () {
    FromTextBloc build() => FromTextBloc(
      language: Language.en,
      translator: translator,
      settings: fakeSettings(),
      queue: queue,
      drafts: drafts,
    );

    FromTextSelecting selecting(FromTextBloc bloc) =>
        bloc.state as FromTextSelecting;

    List<String> items(FromTextBloc bloc) => [
      for (final each in selecting(bloc).expressions) each.text,
    ];

    Future<void> send(FromTextBloc bloc, List<FromTextEvent> events) async {
      for (final event in events) {
        bloc.add(event);
        await pumpEventQueue();
      }
    }

    for (final (name, text) in [('blank', '  \n '), ('too long', 'a' * 2001)]) {
      blocTest(
        'ignores a $name text',
        build: build,
        act: (bloc) => bloc.add(FromTextConfirmed(text)),
        expect: () => <FromTextState>[],
        verify: (_) => expect(translator.translatedTexts, isEmpty),
      );
    }

    test('accepts a text of 2000 characters', () {
      expect(FromTextBloc.canConfirm('a' * 2000), isTrue);
    });

    blocTest(
      'shows the text at once and then its translation',
      build: build,
      act: (bloc) => bloc.add(const FromTextConfirmed(sentence)),
      expect: () => [
        isA<FromTextSelecting>().having(
          (state) => state.translation,
          'translation',
          isNull,
        ),
        isA<FromTextSelecting>().having(
          (state) => state.translation,
          'translation',
          isA<Translated>(),
        ),
      ],
    );

    test('keeps the selection for an unchanged text only', () async {
      final bloc = build();
      addTearDown(bloc.close);
      await send(bloc, const [
        FromTextConfirmed(sentence),
        FromTextWordTapped(1),
        FromTextExpressionCompleted(),
        FromTextBackRequested(),
      ]);
      expect(bloc.state, const FromTextEntering());

      await send(bloc, const [FromTextConfirmed(sentence)]);
      expect(items(bloc), ['gave']);
      expect(translator.translatedTexts, hasLength(1));

      await send(bloc, const [
        FromTextBackRequested(),
        FromTextConfirmed('She ran.'),
      ]);
      expect(items(bloc), isEmpty);
      expect(translator.translatedTexts, [sentence, 'She ran.']);
    });

    test('takes a translation that arrives after going back', () async {
      final bloc = build();
      addTearDown(bloc.close);
      final translation = Completer<TextTranslation>();
      translator.onTranslate = (_) => translation.future;
      await send(bloc, const [
        FromTextConfirmed(sentence),
        FromTextBackRequested(),
      ]);

      translation.complete(const Translated('Он сдался.'));
      await pumpEventQueue();
      expect(bloc.state, const FromTextEntering());
      await send(bloc, const [FromTextConfirmed(sentence)]);

      expect(selecting(bloc).translation, isA<Translated>());
      expect(translator.translatedTexts, hasLength(1));
    });

    test('requests a failed translation again', () async {
      final bloc = build();
      addTearDown(bloc.close);
      translator.onTranslate = (_) async =>
          const TranslationFailed(StepError.network);
      await send(bloc, const [FromTextConfirmed(sentence)]);
      translator.onTranslate = (_) async => const Translated('Он сдался.');

      await send(bloc, const [FromTextTranslationRetried()]);

      expect(selecting(bloc).translation, isA<Translated>());
      expect(translator.translatedTexts, hasLength(2));
    });

    const done = FromTextExpressionCompleted();

    Future<FromTextBloc> selectingIn(
      List<FromTextEvent> events, [
      String text = sentence,
    ]) async {
      final bloc = build();
      addTearDown(bloc.close);
      await send(bloc, [FromTextConfirmed(text), ...events]);
      return bloc;
    }

    test('makes two separate words two items', () async {
      final bloc = await selectingIn(const [
        FromTextWordTapped(0),
        done,
        FromTextWordTapped(1),
        done,
      ]);

      expect(items(bloc), ['He', 'gave']);
    });

    test('collects separated words into one item on Done', () async {
      final bloc = await selectingIn(const [
        FromTextWordTapped(3),
        FromTextWordTapped(1),
      ]);
      expect(items(bloc), isEmpty);
      expect(selecting(bloc).open, {1, 3});

      await send(bloc, const [done]);

      expect(items(bloc), ['gave up']);
      expect(selecting(bloc).open, isEmpty);
    });

    test('removes a collected word by a second tap', () async {
      final bloc = await selectingIn(const [
        FromTextWordTapped(1),
        FromTextWordTapped(3),
        FromTextWordTapped(1),
      ]);

      expect(selecting(bloc).open, {3});
    });

    test('clears the new expression as a whole', () async {
      final bloc = await selectingIn(const [
        FromTextWordTapped(0),
        done,
        FromTextWordTapped(1),
        FromTextWordTapped(3),
        FromTextExpressionCleared(),
      ]);

      expect(selecting(bloc).open, isEmpty);
      expect(items(bloc), ['He']);
    });

    test('unmarks the words of a removed item', () async {
      final bloc = await selectingIn(const [
        FromTextWordTapped(1),
        done,
        FromTextSelectionRemoved(0),
      ]);

      expect(items(bloc), isEmpty);
      expect(selecting(bloc).itemTokens, isEmpty);
    });

    test('moves a word of an item into the new expression', () async {
      final bloc = await selectingIn(const [
        FromTextWordTapped(1),
        FromTextWordTapped(3),
        done,
        FromTextWordTapped(3),
      ]);

      expect(items(bloc), ['gave']);
      expect(selecting(bloc).open, {3});
    });

    test('refuses an expression over 60 characters', () async {
      final bloc = await selectingIn(const [
        FromTextWordTapped(0),
        FromTextWordTapped(1),
      ], '${'a' * 40} ${'b' * 40}');

      expect(selecting(bloc).open, {0});
      expect(selecting(bloc).problem, FromTextProblem.expressionTooLong);
    });

    test('saves the items without the unfinished expression', () async {
      final bloc = await selectingIn(const [
        FromTextWordTapped(1),
        done,
        FromTextWordTapped(3),
        FromTextSaveRequested(),
      ]);

      expect(bloc.state, const FromTextSaved(needsAiSetup: false));
      expect(queue.textSaves.single.words, ['gave']);
    });

    test('saves nothing without an item', () async {
      final bloc = await selectingIn(const [
        FromTextWordTapped(1),
        FromTextSaveRequested(),
      ]);

      expect(bloc.state, isA<FromTextSelecting>());
      expect(queue.textSaves, isEmpty);
    });

    test('saves while the translation is still running', () async {
      final bloc = build();
      addTearDown(bloc.close);
      final translation = Completer<TextTranslation>();
      translator.onTranslate = (_) => translation.future;

      await send(bloc, const [
        FromTextConfirmed(sentence),
        FromTextWordTapped(1),
        FromTextExpressionCompleted(),
        FromTextSaveRequested(),
      ]);

      expect(bloc.state, const FromTextSaved(needsAiSetup: false));
      expect(queue.textSaves.single.translation, isNull);
      translation.complete(const Translated('Поздно.'));
      await pumpEventQueue();
      expect(bloc.state, const FromTextSaved(needsAiSetup: false));
    });
  });

  group('From text drafts', () {
    late SettingsRepository settings;

    setUp(() => settings = fakeSettings());

    Future<void> send(FromTextBloc bloc, List<FromTextEvent> events) async {
      for (final event in events) {
        bloc.add(event);
        await pumpEventQueue();
      }
    }

    Future<FromTextBloc> open({Language language = Language.en}) async {
      final bloc = FromTextBloc(
        language: language,
        translator: translator,
        settings: settings,
        queue: queue,
        drafts: drafts,
      );
      addTearDown(bloc.close);
      await send(bloc, const [FromTextOpened()]);
      return bloc;
    }

    const selection = [
      FromTextConfirmed(sentence),
      FromTextWordTapped(1),
      FromTextExpressionCompleted(),
      FromTextWordTapped(3),
    ];

    Future<void> leave(List<FromTextEvent> events) async {
      final bloc = await open();
      await send(bloc, events);
      await bloc.close();
    }

    test('resumes the selection with its translation', () async {
      await leave(selection);

      final bloc = await open();

      final state = bloc.state as FromTextSelecting;
      expect(state.items, [
        {1},
      ]);
      expect(state.open, {3});
      expect(state.translation, isA<Translated>());
      expect(translator.translatedTexts, hasLength(1));
    });

    test('resumes the text step and keeps the selection for later', () async {
      await leave(const [...selection, FromTextBackRequested()]);

      final bloc = await open();
      expect(bloc.state, const FromTextEntering(restored: sentence));
      await send(bloc, const [FromTextConfirmed(sentence)]);

      expect((bloc.state as FromTextSelecting).open, {3});
    });

    test('discards the selection of a text that changed', () async {
      await leave(const [
        ...selection,
        FromTextBackRequested(),
        FromTextEdited('She ran.'),
      ]);

      final bloc = await open();
      expect(bloc.state, const FromTextEntering(restored: 'She ran.'));
      await send(bloc, const [FromTextConfirmed('She ran.')]);

      final state = bloc.state as FromTextSelecting;
      expect(state.items, isEmpty);
      expect(state.open, isEmpty);
    });

    test('translates again for another native language', () async {
      await leave(selection);
      await settings.setNativeLanguage(Language.fr);

      await open();

      expect(translator.translatedTexts, hasLength(2));
    });

    test('requests a translation that had not arrived', () async {
      translator.onTranslate = (_) => Completer<TextTranslation>().future;
      await leave(selection);
      translator.onTranslate = (_) async => const Translated('Он сдался.');

      final bloc = await open();

      expect((bloc.state as FromTextSelecting).translation, isA<Translated>());
    });

    test('does not show the draft of another language', () async {
      await leave(selection);

      final bloc = await open(language: Language.fr);

      expect(bloc.state, const FromTextEntering());
    });

    test('is cleared once words are saved', () async {
      await leave(const [...selection, FromTextSaveRequested()]);

      final bloc = await open();

      expect(bloc.state, const FromTextEntering());
      expect(await drafts.textDraft(Language.en), const TextDraft());
    });

    test('is kept when saving fails', () async {
      queue.textSaveFailure = Exception('disk full');
      final bloc = await open();

      await send(bloc, const [...selection, FromTextSaveRequested()]);

      expect((await drafts.textDraft(Language.en)).items, [
        {1},
      ]);
    });

    test('is cleared by a save that outlives the window', () async {
      final saved = Completer<bool>();
      queue.textSaveResult = saved.future;
      final bloc = await open();
      await send(bloc, const [...selection, FromTextSaveRequested()]);
      final closing = bloc.close();

      saved.complete(false);
      await closing;
      await pumpEventQueue();

      expect(await drafts.textDraft(Language.en), const TextDraft());
    });

    test('changed after a save began survives it', () async {
      final saved = Completer<bool>();
      queue.textSaveResult = saved.future;
      await leave(const [...selection, FromTextSaveRequested()]);
      await leave(const [FromTextExpressionCompleted()]);

      saved.complete(false);
      await pumpEventQueue();

      expect((await drafts.textDraft(Language.en)).items, hasLength(2));
    });
  });

  group('From text steps', () {
    Object? result;

    Future<void> open(WidgetTester tester) async {
      result = null;
      await tester.pumpWidget(
        MultiRepositoryProvider(
          providers: [
            RepositoryProvider<DraftRepository>.value(value: drafts),
            RepositoryProvider<WordQueue>.value(value: queue),
            RepositoryProvider<TextTranslator>.value(value: translator),
            RepositoryProvider<SettingsRepository>.value(value: fakeSettings()),
          ],
          child: MaterialApp(
            theme: appTheme(Brightness.light),
            home: Builder(
              builder: (context) => TextButton(
                onPressed: () async => result = await AddWordWindow.show(
                  context,
                  Language.en,
                  step: AddWordStep.fromText,
                ),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
    }

    Future<void> confirm(WidgetTester tester, [String text = sentence]) async {
      await tester.enterText(find.byType(TextField), text);
      await tester.pump();
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
    }

    Future<void> tapWord(WidgetTester tester, String word) async {
      await tester.tapOnText(find.textRange.ofSubstring(word));
      await tester.pumpAndSettle();
    }

    Future<void> addItem(WidgetTester tester, List<String> words) async {
      for (final word in words) {
        await tapWord(tester, word);
      }
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
    }

    FilledButton button(WidgetTester tester, String label) => tester.widget(
      find.ancestor(of: find.text(label), matching: find.byType(FilledButton)),
    );

    testWidgets('sends nothing before confirmation and states the limit', (
      tester,
    ) async {
      await open(tester);
      expect(button(tester, 'Continue').onPressed, isNull);

      await tester.enterText(find.byType(TextField), 'a' * 2001);
      await tester.pump();

      expect(find.textContaining('up to 2000 characters'), findsOneWidget);
      expect(button(tester, 'Continue').onPressed, isNull);
      expect(translator.translatedTexts, isEmpty);
    });

    testWidgets('shows the translation under the text', (tester) async {
      await open(tester);

      await confirm(tester);

      expect(find.text('Перевод текста.'), findsOneWidget);
      expect(button(tester, 'Save words').onPressed, isNull);
    });

    testWidgets('collects tapped words in a new expression', (tester) async {
      await open(tester);
      await confirm(tester);
      expect(find.text('Nothing selected yet'), findsOneWidget);

      await tapWord(tester, 'up');
      await tapWord(tester, 'gave');

      expect(find.text('Nothing selected yet'), findsNothing);
      expect(find.text('New expression'), findsOneWidget);
      expect(find.text('gave up'), findsOneWidget);
      expect(find.byType(InputChip), findsNothing);
      expect(button(tester, 'Save words').onPressed, isNull);

      await tester.tap(find.byTooltip('Clear expression'));
      await tester.pumpAndSettle();

      expect(find.text('Nothing selected yet'), findsOneWidget);
    });

    testWidgets('marks the pill with its punctuation, not the saved word', (
      tester,
    ) async {
      await open(tester);
      await confirm(tester, 'Run,\n"up." - now');

      expect(find.text('Run,'), findsOneWidget);
      expect(find.text('"up."'), findsOneWidget);
      await addItem(tester, ['up']);

      expect(find.widgetWithText(InputChip, 'up'), findsOneWidget);
      expectSharedChipLook(tester, 'up', within: InputChip, selected: false);
    });

    testWidgets('scrolls the longest text above the panel', (tester) async {
      await open(tester);
      await confirm(tester, ('word ' * 400).trim());
      final save = tester.getTopLeft(find.text('Save words'));

      await tester.drag(
        find.byType(SingleChildScrollView).first,
        const Offset(0, -2000),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(tester.getTopLeft(find.text('Save words')), save);
      expect(tester.getTopLeft(find.byType(SelectableWords)).dy, lessThan(0));
    });

    testWidgets('resumes the step left after closing', (tester) async {
      await open(tester);
      await confirm(tester);
      await tapWord(tester, 'gave');
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(find.text('New expression'), findsOneWidget);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.text(sentence), findsOneWidget);
    });

    testWidgets('clears the text and its draft', (tester) async {
      await open(tester);
      expect(find.byTooltip('Clear text'), findsNothing);
      await confirm(tester);
      await addItem(tester, ['gave']);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Clear text'));
      await tester.pumpAndSettle();

      expect(find.byTooltip('Clear text'), findsNothing);
      expect(find.text(sentence), findsNothing);
      expect(await drafts.textDraft(Language.en), const TextDraft());
      await confirm(tester);
      expect(find.text('Nothing selected yet'), findsOneWidget);
    });

    testWidgets('leaves the text readable in a low window', (tester) async {
      setWindowSize(tester, const Size(900, 420));
      await open(tester);
      await confirm(tester, ('word ' * 400).trim());

      final top = tester.getTopLeft(find.byType(SelectableWords)).dy;
      final panel = tester.getTopLeft(find.byType(SelectionPanel)).dy;

      expect(panel - top, greaterThan(40));
    });

    testWidgets('keeps many chips in one row', (tester) async {
      await open(tester);
      final words = [for (var i = 0; i < 12; i++) 'word$i'];
      await confirm(tester, words.join(' '));
      final bloc = tester
          .element(find.byType(SelectionStep))
          .read<FromTextBloc>();
      for (var i = 0; i < words.length; i++) {
        bloc
          ..add(FromTextWordTapped(i))
          ..add(const FromTextExpressionCompleted());
      }
      await tester.pumpAndSettle();

      final tops = {
        for (final chip in find.byType(InputChip).evaluate())
          tester.getTopLeft(find.byWidget(chip.widget)).dy,
      };
      expect(tops, hasLength(1));
      expect(find.text('Save words · 12'), findsOneWidget);
    });

    testWidgets('explains a failed translation and still saves', (
      tester,
    ) async {
      translator.onTranslate = (_) async =>
          const TranslationFailed(StepError.network);
      await open(tester);
      await confirm(tester);
      expect(
        find.text('Not translated · Needs an internet connection'),
        findsOneWidget,
      );
      expect(find.text('Retry'), findsOneWidget);

      await addItem(tester, ['gave']);
      await tester.tap(find.text('Save words · 1'));
      await tester.pumpAndSettle();

      expect(queue.textSaves.single.words, ['gave']);
      expect(result, isA<FromTextSaved>());
    });

    testWidgets('selects words and an expression and removes a chip', (
      tester,
    ) async {
      await open(tester);
      await confirm(tester);

      await addItem(tester, ['He']);
      await addItem(tester, ['gave', 'up']);
      expect(find.widgetWithText(InputChip, 'gave up'), findsOneWidget);
      expect(find.text('Save words · 2'), findsOneWidget);
      await tester.tap(
        find.descendant(
          of: find.widgetWithText(InputChip, 'He'),
          matching: find.byIcon(Icons.close),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save words · 1'));
      await tester.pumpAndSettle();

      final save = queue.textSaves.single;
      expect((save.text, save.translation), (sentence, 'Перевод текста.'));
      expect(save.words, ['gave up']);
      expect(find.byType(AddWordWindow), findsNothing);
    });

    testWidgets('keeps nothing when closed without saving', (tester) async {
      await open(tester);
      await confirm(tester);
      await tapWord(tester, 'gave');

      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();

      expect(queue.textSaves, isEmpty);
      expect(result, isNull);
    });

    testWidgets('reports that a key is missing', (tester) async {
      queue.needsAiSetup = true;
      await open(tester);
      await confirm(tester);
      await addItem(tester, ['gave']);

      await tester.tap(find.text('Save words · 1'));
      await tester.pumpAndSettle();

      expect(result, const FromTextSaved(needsAiSetup: true));
    });
  });
}
