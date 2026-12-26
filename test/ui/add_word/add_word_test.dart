import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/use_cases/word_queue.dart';
import 'package:lexicon/ui/add_word/view_models/add_word_bloc.dart';
import 'package:lexicon/ui/add_word/widgets/add_word_sheet.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/fakes.dart';

void main() {
  late FakeWordQueue queue;

  setUp(() => queue = FakeWordQueue());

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
        build: () => AddWordBloc(queue),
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
      const AddedWord('run-id', needsApiKey: true),
      const AddWordCompleted(wordId: 'run-id', needsApiKey: true),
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

    blocTest(
      'ignores a second submission while saving',
      setUp: () => queue.onAdd = (_) => Completer<AddedWord>().future,
      build: () => AddWordBloc(queue),
      act: (bloc) => bloc
        ..add(const AddWordSubmitted('ran'))
        ..add(const AddWordSubmitted('ran')),
      expect: () => [const AddWordSaving()],
      verify: (_) => expect(queue.addedInputs, ['ran']),
    );

    blocTest(
      'editing clears a previous message',
      build: () => AddWordBloc(queue),
      seed: () => const AddWordFailed(AddWordFailure.tooLong),
      act: (bloc) => bloc.add(const AddWordInputChanged()),
      expect: () => [const AddWordEditing()],
    );
  });

  group('AddWordSheet', () {
    var fromTextCount = 0;

    Future<void> openSheet(WidgetTester tester) async {
      await tester.pumpWidget(
        RepositoryProvider<WordQueue>.value(
          value: queue,
          child: MaterialApp(
            home: Builder(
              builder: (context) => TextButton(
                onPressed: () => AddWordSheet.show(
                  context,
                  Language.fr,
                  onFromText: () => fromTextCount++,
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
      expect(find.byType(AddWordSheet), findsNothing);
    });

    testWidgets('is a dialog on desktop', (tester) async {
      await openSheet(tester);

      expect(find.byType(Dialog), findsOneWidget);
      expect(find.byType(BottomSheet), findsNothing);
    }, variant: TargetPlatformVariant.desktop());

    testWidgets('closes and offers to add from a text', (tester) async {
      fromTextCount = 0;
      await openSheet(tester);

      await tester.tap(find.text('From text'));
      await tester.pumpAndSettle();

      expect(fromTextCount, 1);
      expect(find.byType(AddWordSheet), findsNothing);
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
