import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/data/repositories/draft_repository.dart';
import 'package:lexicon/data/repositories/settings_repository.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/use_cases/context/text_translator.dart';
import 'package:lexicon/domain/use_cases/word_queue.dart';
import 'package:lexicon/ui/add_word/view_models/add_word_bloc.dart';
import 'package:lexicon/ui/add_word/widgets/add_word_window.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/fakes.dart';

void main() {
  late FakeWordQueue queue;
  late DraftRepository drafts;

  setUp(() {
    queue = FakeWordQueue();
    drafts = fakeDrafts();
  });

  AddWordBloc buildBloc() =>
      AddWordBloc(language: Language.fr, queue: queue, drafts: drafts);

  group('AddWordBloc', () {
    void emitsAfterSubmit(
      Object outcome,
      AddWordState expected, {
      List<Matcher> errors = const [],
    }) {
      blocTest(
        '$outcome leads to ${expected.runtimeType}',
        setUp: () =>
            queue.onAdd = (_) async =>
                outcome is AddedWord ? outcome : throw outcome,
        build: buildBloc,
        act: (bloc) => bloc.add(const AddWordSubmitted('ran')),
        expect: () => [const AddWordSaving(), expected],
        errors: () => errors,
      );
    }

    emitsAfterSubmit(
      const AddedWord('run-id'),
      const AddWordCompleted(wordId: 'run-id'),
    );
    emitsAfterSubmit(
      const AddedWord('run-id', wasAlreadySaved: true),
      const AddWordCompleted(wordId: 'run-id', wasAlreadySaved: true),
    );
    emitsAfterSubmit(
      const AddedWord('run-id', needsAiSetup: true),
      const AddWordCompleted(wordId: 'run-id', needsAiSetup: true),
    );
    emitsAfterSubmit(
      const InputTooLong(),
      const AddWordFailed(AddWordFailure.tooLong),
    );
    emitsAfterSubmit(
      Exception('disk full'),
      const AddWordFailed(AddWordFailure.unexpected),
      errors: [isException],
    );

    Future<void> send(AddWordBloc bloc, AddWordEvent event) async {
      bloc.add(event);
      await pumpEventQueue();
    }

    test('restores the word typed before', () async {
      final first = buildBloc();
      await send(first, const AddWordInputChanged('ov'));
      await first.close();
      final reopened = buildBloc();
      addTearDown(reopened.close);

      await send(reopened, const AddWordOpened());

      expect(reopened.state, const AddWordEditing(restored: 'ov'));
    });

    test('forgets an accepted word, even after being closed', () async {
      final accepted = Completer<AddedWord>();
      queue.onAdd = (_) => accepted.future;
      final bloc = buildBloc();
      await send(bloc, const AddWordInputChanged('ran'));
      await send(bloc, const AddWordSubmitted('ran'));
      final closing = bloc.close();

      accepted.complete(const AddedWord('run-id'));
      await closing;
      await pumpEventQueue();

      expect(await drafts.word(Language.fr), '');
    });

    test('keeps a word typed while an earlier one was saved', () async {
      final accepted = Completer<AddedWord>();
      queue.onAdd = (_) => accepted.future;
      final bloc = buildBloc();
      addTearDown(bloc.close);
      await send(bloc, const AddWordSubmitted('ran'));
      await drafts.saveWord(Language.fr, 'oven');

      accepted.complete(const AddedWord('run-id'));
      await pumpEventQueue();

      expect(await drafts.word(Language.fr), 'oven');
    });

    test('keeps a refused word', () async {
      queue.onAdd = (_) async => throw const InputTooLong();
      final bloc = buildBloc();
      addTearDown(bloc.close);
      await send(bloc, const AddWordInputChanged('ran'));

      await send(bloc, const AddWordSubmitted('ran'));

      expect(await drafts.word(Language.fr), 'ran');
    });

    blocTest(
      'ignores a second submission while saving',
      setUp: () => queue.onAdd = (_) => Completer<AddedWord>().future,
      build: buildBloc,
      act: (bloc) => bloc
        ..add(const AddWordSubmitted('ran'))
        ..add(const AddWordSubmitted('ran')),
      expect: () => [const AddWordSaving()],
      verify: (_) => expect(queue.addedInputs, ['ran']),
    );

    blocTest(
      'editing clears a previous message',
      build: buildBloc,
      seed: () => const AddWordFailed(AddWordFailure.tooLong),
      act: (bloc) => bloc.add(const AddWordInputChanged('a')),
      expect: () => [const AddWordEditing()],
    );
  });

  group('AddWordWindow', () {
    Future<void> openSheet(WidgetTester tester) async {
      await tester.pumpWidget(
        MultiRepositoryProvider(
          providers: [
            RepositoryProvider<WordQueue>.value(value: queue),
            RepositoryProvider<DraftRepository>.value(value: drafts),
            RepositoryProvider<TextTranslator>.value(
              value: FakeTextTranslator(),
            ),
            RepositoryProvider<SettingsRepository>.value(value: fakeSettings()),
          ],
          child: MaterialApp(
            home: Builder(
              builder: (context) => TextButton(
                onPressed: () => AddWordWindow.show(context, Language.fr),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
    }

    testWidgets('sends nothing while typing or for blank input', (
      tester,
    ) async {
      await openSheet(tester);

      await tester.enterText(find.byType(TextField), 'thorough');
      await tester.enterText(find.byType(TextField), '   ');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();

      expect(queue.addedInputs, isEmpty);
      final button = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(button.onPressed, isNull);
    });

    testWidgets('the keyboard action submits once and closes', (tester) async {
      queue.onAdd = (_) async => const AddedWord('run-id');
      await openSheet(tester);

      await tester.enterText(find.byType(TextField), 'ran');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      expect(queue.addedInputs, ['ran']);
      expect(find.byType(AddWordWindow), findsNothing);
    });

    testWidgets('shows the unfinished word again', (tester) async {
      await openSheet(tester);
      await tester.enterText(find.byType(TextField), 'ov');
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(find.text('ov'), findsOneWidget);
    });

    testWidgets('explains that the input is too long', (tester) async {
      queue.onAdd = (_) async => throw const InputTooLong();
      await openSheet(tester);

      await tester.enterText(find.byType(TextField), 'a' * 61);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      expect(find.textContaining('up to 60 characters'), findsOneWidget);
    });
  });
}
