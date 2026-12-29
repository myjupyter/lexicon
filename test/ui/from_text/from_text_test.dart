import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/data/repositories/settings_repository.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/pipeline.dart';
import 'package:lexicon/domain/use_cases/context/text_translator.dart';
import 'package:lexicon/domain/use_cases/word_queue.dart';
import 'package:lexicon/ui/add_word/widgets/add_word_window.dart';
import 'package:lexicon/ui/from_text/view_models/from_text_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/fakes.dart';

const sentence = 'He gave it up.';

void main() {
  late FakeWordQueue queue;
  late FakeTextTranslator translator;

  setUp(() {
    queue = FakeWordQueue();
    translator = FakeTextTranslator();
  });

  group('FromTextBloc', () {
    FromTextBloc build() => FromTextBloc(
      language: Language.en,
      translator: translator,
      settings: fakeSettings(),
      queue: queue,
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

    test('joins separated words into one expression', () async {
      final bloc = build();
      addTearDown(bloc.close);

      await send(bloc, const [
        FromTextConfirmed(sentence),
        FromTextWordTapped(0),
        FromTextExpressionModeToggled(),
        FromTextWordTapped(3),
        FromTextWordTapped(1),
        FromTextExpressionModeToggled(),
      ]);

      expect(items(bloc), ['He', 'gave up']);
      await send(bloc, const [FromTextWordTapped(3)]);
      expect(items(bloc), ['He']);
    });

    test('takes a selected word into the expression', () async {
      final bloc = build();
      addTearDown(bloc.close);

      await send(bloc, const [
        FromTextConfirmed(sentence),
        FromTextWordTapped(1),
        FromTextExpressionModeToggled(),
        FromTextWordTapped(3),
        FromTextWordTapped(1),
      ]);

      expect(items(bloc), ['gave up']);
    });

    test('refuses an expression over 60 characters', () async {
      final bloc = build();
      addTearDown(bloc.close);

      await send(bloc, [
        FromTextConfirmed('${'a' * 40} ${'b' * 40}'),
        const FromTextExpressionModeToggled(),
        const FromTextWordTapped(0),
        const FromTextWordTapped(1),
      ]);

      expect(items(bloc), ['a' * 40]);
      expect(selecting(bloc).problem, FromTextProblem.expressionTooLong);
    });

    test('saves while the translation is still running', () async {
      final bloc = build();
      addTearDown(bloc.close);
      final translation = Completer<TextTranslation>();
      translator.onTranslate = (_) => translation.future;

      await send(bloc, const [
        FromTextConfirmed(sentence),
        FromTextWordTapped(1),
        FromTextSaveRequested(),
      ]);

      expect(bloc.state, const FromTextSaved(needsApiKey: false));
      expect(queue.textSaves.single.translation, isNull);
      translation.complete(const Translated('Поздно.'));
      await pumpEventQueue();
      expect(bloc.state, const FromTextSaved(needsApiKey: false));
    });
  });

  group('From text steps', () {
    Object? result;

    Future<void> open(WidgetTester tester) async {
      result = null;
      await tester.pumpWidget(
        MultiRepositoryProvider(
          providers: [
            RepositoryProvider<WordQueue>.value(value: queue),
            RepositoryProvider<TextTranslator>.value(value: translator),
            RepositoryProvider<SettingsRepository>.value(value: fakeSettings()),
          ],
          child: MaterialApp(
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

      await tapWord(tester, 'gave');
      await tester.tap(find.text('Save words'));
      await tester.pumpAndSettle();

      expect(queue.textSaves.single.words, ['gave']);
      expect(result, isA<FromTextSaved>());
    });

    testWidgets('selects words and an expression and removes a chip', (
      tester,
    ) async {
      await open(tester);
      await confirm(tester);

      await tapWord(tester, 'He');
      final hint = find.textContaining('into one expression');
      expect(hint, findsNothing);
      await tester.tap(find.text('Select expression'));
      await tester.pumpAndSettle();
      expect(hint, findsOneWidget);
      await tapWord(tester, 'gave');
      await tapWord(tester, 'up');
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(hint, findsNothing);
      expect(find.widgetWithText(InputChip, 'gave up'), findsOneWidget);
      await tester.tap(
        find.descendant(
          of: find.widgetWithText(InputChip, 'He'),
          matching: find.byIcon(Icons.clear),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save words'));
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
      queue.needsApiKey = true;
      await open(tester);
      await confirm(tester);
      await tapWord(tester, 'gave');

      await tester.tap(find.text('Save words'));
      await tester.pumpAndSettle();

      expect(result, const FromTextSaved(needsApiKey: true));
    });
  });
}
