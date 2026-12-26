import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/domain/models/analysis_result.dart';
import 'package:lexicon/domain/models/language_model.dart';
import 'package:lexicon/domain/use_cases/analyze_word.dart';
import 'package:lexicon/ui/add_word/view_models/add_word_bloc.dart';
import 'package:lexicon/ui/add_word/widgets/add_word_sheet.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/fakes.dart';
import '../../../testing/sample_words.dart';

void main() {
  late FakeAnalyzeWord analyzeWord;

  setUp(() => analyzeWord = FakeAnalyzeWord());

  group('AddWordBloc', () {
    void emitsAfterSubmit(
      Object outcome,
      AddWordState expected, {
      List<Matcher> errors = const [],
    }) {
      blocTest(
        '$outcome leads to ${expected.runtimeType}',
        setUp: () =>
            analyzeWord.onAnalyze = (_) async =>
                outcome is AnalysisResult ? outcome : throw outcome,
        build: () => AddWordBloc(analyzeWord),
        act: (bloc) => bloc.add(const AddWordSubmitted('ran')),
        expect: () => [const AddWordAnalyzing(), expected],
        errors: () => errors,
      );
    }

    emitsAfterSubmit(
      Analyzed(russianRun()),
      const AddWordCompleted(wordId: 'run-id', wasAlreadySaved: false),
    );
    emitsAfterSubmit(
      const AlreadySaved('run-id'),
      const AddWordCompleted(wordId: 'run-id', wasAlreadySaved: true),
    );
    emitsAfterSubmit(
      const Misspelled('receive'),
      const AddWordMisspelled('receive'),
    );
    final failures = <Object, AddWordFailure>{
      const WrongLanguage(): AddWordFailure.wrongLanguage,
      const NotAWord(): AddWordFailure.notAWord,
      const InputTooLong(): AddWordFailure.tooLong,
      const InvalidModelOutput(): AddWordFailure.invalidOutput,
      const Network(): AddWordFailure.network,
      const RateLimited(): AddWordFailure.rateLimited,
      const InvalidKey(): AddWordFailure.invalidKey,
      const MissingApiKey(): AddWordFailure.missingKey,
      const RegionUnsupported(): AddWordFailure.regionUnsupported,
      const Blocked(): AddWordFailure.blocked,
      const ServerError(): AddWordFailure.serverError,
    };
    failures.forEach(
      (outcome, failure) => emitsAfterSubmit(outcome, AddWordFailed(failure)),
    );
    emitsAfterSubmit(
      Exception('disk full'),
      const AddWordFailed(AddWordFailure.unexpected),
      errors: [isException],
    );

    blocTest(
      'ignores a second submission while analyzing',
      setUp: () =>
          analyzeWord.onAnalyze = (_) => Completer<AnalysisResult>().future,
      build: () => AddWordBloc(analyzeWord),
      act: (bloc) => bloc
        ..add(const AddWordSubmitted('ran'))
        ..add(const AddWordSubmitted('ran')),
      expect: () => [const AddWordAnalyzing()],
      verify: (_) => expect(analyzeWord.analyzedInputs, ['ran']),
    );

    blocTest(
      'editing clears a previous message',
      build: () => AddWordBloc(analyzeWord),
      seed: () => const AddWordFailed(AddWordFailure.notAWord),
      act: (bloc) => bloc.add(const AddWordInputChanged()),
      expect: () => [const AddWordEditing()],
    );
  });

  group('AddWordSheet', () {
    Future<void> openSheet(WidgetTester tester) async {
      await tester.pumpWidget(
        MultiRepositoryProvider(
          providers: [
            RepositoryProvider<AnalyzeWord>.value(value: analyzeWord),
            RepositoryProvider(create: (_) => fakeSettings()),
          ],
          child: MaterialApp(
            home: Builder(
              builder: (context) => TextButton(
                onPressed: () => AddWordSheet.show(context),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
    }

    Future<void> submit(WidgetTester tester, String input) async {
      await tester.enterText(find.byType(TextField), input);
      await tester.pump();
      await tester.tap(find.text('Analyze'));
      await tester.pump();
    }

    testWidgets('sends nothing while typing or for blank input', (
      tester,
    ) async {
      await openSheet(tester);

      await tester.enterText(find.byType(TextField), 'thorough');
      await tester.enterText(find.byType(TextField), '   ');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();

      expect(analyzeWord.analyzedInputs, isEmpty);
      final button = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(button.onPressed, isNull);
    });

    testWidgets('the keyboard action submits once', (tester) async {
      analyzeWord.onAnalyze = (_) async => const NotAWord();
      await openSheet(tester);

      await tester.enterText(find.byType(TextField), 'asdfg');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      expect(analyzeWord.analyzedInputs, ['asdfg']);
      expect(find.text('This does not look like a word.'), findsOneWidget);
      expect(find.text('asdfg'), findsOneWidget);
    });

    testWidgets('cannot be dismissed while analyzing', (tester) async {
      final analysis = Completer<AnalysisResult>();
      analyzeWord.onAnalyze = (_) => analysis.future;
      await openSheet(tester);
      await submit(tester, 'ran');

      await tester.tapAt(const Offset(10, 10));
      await tester.pump(const Duration(seconds: 1));
      await tester.fling(find.byType(AddWordSheet), const Offset(0, 400), 2000);
      await tester.pump(const Duration(seconds: 1));
      await tester.binding.handlePopRoute();
      await tester.pump(const Duration(seconds: 1));

      expect(find.byType(AddWordSheet), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);

      analysis.complete(const NotAWord());
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(find.byType(AddWordSheet), findsNothing);
    });

    testWidgets('accepting a suggestion analyzes it', (tester) async {
      analyzeWord.onAnalyze = (_) async => const Misspelled('receive');
      await openSheet(tester);
      await submit(tester, 'recieve');
      await tester.pumpAndSettle();

      await tester.tap(find.text('Use “receive”'));
      await tester.pumpAndSettle();

      expect(analyzeWord.analyzedInputs, ['recieve', 'receive']);
    });

    testWidgets('retry repeats the analysis', (tester) async {
      analyzeWord.onAnalyze = (_) => throw const Network();
      await openSheet(tester);
      await submit(tester, 'ran');
      await tester.pumpAndSettle();

      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(analyzeWord.analyzedInputs, ['ran', 'ran']);
    });

    testWidgets('an invalid key offers settings and keeps the text', (
      tester,
    ) async {
      analyzeWord.onAnalyze = (_) => throw const InvalidKey();
      await openSheet(tester);
      await submit(tester, 'ran');
      await tester.pumpAndSettle();

      await tester.tap(find.text('Open settings'));
      await tester.pumpAndSettle();
      expect(find.text('Studied language'), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('ran'), findsOneWidget);
    });
  });
}
