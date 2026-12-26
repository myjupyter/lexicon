import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/ui/lexicon_app.dart';
import 'package:lexicon/ui/words/view_models/words_bloc.dart';

import '../../../testing/fakes.dart';
import '../../../testing/sample_words.dart';

void main() {
  blocTest(
    'WordsBloc loads words',
    build: () => WordsBloc(words: FakeWordRepository([russianRun()])),
    act: (bloc) => bloc.add(const WordsRequested()),
    expect: () => [
      WordsLoaded(words: [russianRun()]),
    ],
  );

  late FakeWordRepository words;

  blocTest(
    'WordsBloc follows changes to the library',
    setUp: () => words = FakeWordRepository(),
    build: () => WordsBloc(words: words),
    act: (bloc) async {
      bloc.add(const WordsRequested());
      await pumpEventQueue();
      words.add(russianRun());
    },
    expect: () => [
      const WordsLoaded(words: []),
      WordsLoaded(words: [russianRun()]),
    ],
  );

  Future<void> openApp(WidgetTester tester, FakeWordRepository words) async {
    await tester.pumpWidget(
      LexiconApp(
        settingsRepository: fakeSettings(),
        wordRepository: words,
        wordQueue: FakeWordQueue(words),
      ),
    );
    await tester.pumpAndSettle();
  }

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
}
