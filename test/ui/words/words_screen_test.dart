import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/data/repositories/word_repository.dart';
import 'package:lexicon/ui/lexicon_app.dart';
import 'package:lexicon/ui/words/view_models/words_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/fakes.dart';
import '../../../testing/sample_words.dart';

void main() {
  blocTest(
    'WordsBloc loads words and key presence',
    build: () => WordsBloc(
      words: FakeWordRepository([russianRun()]),
      settings: fakeSettings(),
    ),
    act: (bloc) => bloc.add(const WordsRequested()),
    expect: () => [
      WordsLoaded(words: [russianRun()], hasApiKey: true),
    ],
  );

  blocTest(
    'WordsBloc reports a missing key',
    build: () => WordsBloc(
      words: FakeWordRepository(),
      settings: fakeSettings(apiKey: null),
    ),
    act: (bloc) => bloc.add(const WordsRequested()),
    expect: () => [const WordsLoaded(words: [], hasApiKey: false)],
  );

  Future<void> openApp(
    WidgetTester tester, {
    WordRepository? words,
    String? apiKey = 'secret-1234',
  }) async {
    await tester.pumpWidget(
      LexiconApp(
        settingsRepository: fakeSettings(apiKey: apiKey),
        wordRepository: words ?? FakeWordRepository(),
        analyzeWord: FakeAnalyzeWord(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('an empty library hints at the add button', (tester) async {
    await openApp(tester);

    expect(find.text('Tap + to add your first word.'), findsOneWidget);
  });

  testWidgets('lists words in order with their previews', (tester) async {
    await openApp(
      tester,
      words: FakeWordRepository([englishReceive(), russianRun()]),
    );

    final receive = find.textContaining('receive  /rɪˈsiːv/');
    final run = find.textContaining('run  /rʌn/');
    expect(tester.getTopLeft(receive).dy, lessThan(tester.getTopLeft(run).dy));
    expect(find.text('бежать, бегать'), findsOneWidget);
    expect(
      find.text('To get something that someone gives you.'),
      findsOneWidget,
    );
  });

  testWidgets('adding without a key leads to settings', (tester) async {
    await openApp(tester, apiKey: null);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(find.text('Add a Gemini API key'), findsOneWidget);

    await tester.tap(find.text('Open settings'));
    await tester.pumpAndSettle();
    expect(find.text('Studied language'), findsOneWidget);
  });
}
