import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/domain/models/practice.dart';
import 'package:lexicon/domain/models/word.dart';
import 'package:lexicon/ui/lexicon_app.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/fakes.dart';
import '../../../testing/sample_words.dart';

void main() {
  late FakePracticeRepository repository;

  Future<void> startSession(WidgetTester tester) async {
    final words = FakeWordRepository([
      for (var i = 4; i >= 0; i--) SavedWord(word: numberedWord(i)),
    ]);
    repository = FakePracticeRepository(words);
    await tester.pumpWidget(
      LexiconApp(
        authRepository: fakeAuthRepository(),
        reviews: fakeReviews(words, repository),
        reminders: fakeReminders(),
        gapPreparation: fakePreparation(),
        practice: fakePractice(repository),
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
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Practice'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start').first);
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String label) async {
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }

  Future<void> type(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField), text);
    await tap(tester, 'Check');
  }

  ReviewResult result() => repository.events.single.result;

  testWidgets('accepts a typed word after a typo', (tester) async {
    await startSession(tester);
    expect(find.text('бежать, бегать'), findsOneWidget);
    expect(find.text('word0'), findsNothing);

    await type(tester, 'wrd0');
    expect(find.text('Not quite · 2 attempts left'), findsOneWidget);
    expect(find.text('wrd0'), findsOneWidget);
    await type(tester, 'word0');

    expect(find.text('Correct'), findsOneWidget);
    expect(find.text('/wɜːd/'), findsOneWidget);
    expect(result(), ReviewResult.hinted);
  });

  testWidgets('shows the answer after the third wrong word', (tester) async {
    await startSession(tester);
    expect(find.text('3 attempts left'), findsOneWidget);

    await type(tester, 'wrong');
    await type(tester, 'wrong');
    expect(find.text('Not quite · 1 attempt left'), findsOneWidget);
    await type(tester, 'wrong');

    expect(find.text('The answer is'), findsOneWidget);
    expect(find.text('word0'), findsOneWidget);
    expect(result(), ReviewResult.missed);
  });

  testWidgets('fills in a hinted letter', (tester) async {
    await startSession(tester);

    await tap(tester, 'Hint (2)');

    expect(find.widgetWithText(TextField, 'w'), findsOneWidget);
    expect(find.text('Hint (1)'), findsOneWidget);
    await type(tester, 'word0');
    expect(result(), ReviewResult.hinted);
  });

  testWidgets('offers a choice of words', (tester) async {
    await startSession(tester);

    await tap(tester, 'Choose from words');
    expect(find.byType(TextField), findsNothing);
    await tap(tester, 'word0');

    expect(result(), ReviewResult.chosen);
  });

  testWidgets('sums up the words by score and opens one', (tester) async {
    await startSession(tester);
    await type(tester, 'word0');
    await tap(tester, 'Next');
    await tap(tester, 'Hint (2)');
    await type(tester, 'word1');
    await tap(tester, 'Next');
    for (var card = 2; card < 5; card++) {
      await tap(tester, 'Show answer');
      await tap(tester, 'Next');
    }
    for (var card = 2; card < 5; card++) {
      await tap(tester, 'Show answer');
      await tap(tester, 'Next');
    }

    expect(find.text('Session finished'), findsOneWidget);
    expect(find.text('Missed · 3'), findsOneWidget);
    expect(find.text('Half · 1'), findsOneWidget);
    expect(find.text('Well · 1'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Missed · 3')).dy,
      lessThan(tester.getTopLeft(find.text('Well · 1')).dy),
    );

    await tap(tester, 'word2');

    expect(find.byTooltip('More'), findsOneWidget);
  });

  testWidgets('keeps the actions at the bottom', (tester) async {
    await startSession(tester);

    final screen = tester.getSize(find.byType(Scaffold).last);
    expect(
      tester.getBottomLeft(find.text('Show answer')).dy,
      greaterThan(screen.height - 48),
    );
  });

  testWidgets('lays the choice out in two columns', (tester) async {
    await startSession(tester);

    await tap(tester, 'Choose from words');

    final corners = [
      for (var i = 0; i < 5; i++) tester.getCenter(find.text('word$i')),
    ];
    expect({for (final corner in corners) corner.dx}, hasLength(2));
    expect({for (final corner in corners) corner.dy}, hasLength(3));
  });

  testWidgets('reveals the answer and moves on', (tester) async {
    await startSession(tester);

    await tap(tester, 'Show answer');
    expect(find.text('word0'), findsOneWidget);
    expect(result(), ReviewResult.revealed);
    await tap(tester, 'Next');

    expect(find.text('2 of 5'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'word0'), findsNothing);
  });
}
