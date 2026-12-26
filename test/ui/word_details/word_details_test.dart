import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/ui/lexicon_app.dart';
import 'package:lexicon/ui/word_details/view_models/word_details_bloc.dart';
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
        settingsRepository: fakeSettings(),
        wordRepository: words,
        wordQueue: FakeWordQueue(words),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('$lemma  /'));
    await tester.pumpAndSettle();
  }

  testWidgets('shows a full card with translations', (tester) async {
    await openWord(tester, 'run');

    for (final text in [
      'run',
      '/rʌn/',
      'Entered as “ran”',
      'Verb',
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
    expect(tester.widget<Text>(translation).style?.color, colors.secondary);
  });

  testWidgets('hides the parts a word does not have', (tester) async {
    await openWord(tester, 'receive');

    expect(find.text('I received a letter.'), findsOneWidget);
    expect(find.text('Grammar'), findsNothing);
    expect(find.textContaining('Entered as'), findsNothing);
  });

  Future<void> answerDeletion(WidgetTester tester, String answer) async {
    await openWord(tester, 'run');
    await tester.tap(find.byTooltip('Delete'));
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
}
