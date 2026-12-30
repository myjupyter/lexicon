import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/domain/models/practice.dart';
import 'package:lexicon/ui/lexicon_app.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/fakes.dart';
import '../../../testing/sample_words.dart';

void main() {
  final now = DateTime(2026, 3, 10);
  const key = ('run-id', ExerciseType.cards);

  Future<FakePracticeRepository> openWord(
    WidgetTester tester, {
    required bool isPractised,
  }) async {
    final words = FakeWordRepository([russianRun()]);
    final repository = FakePracticeRepository(words);
    if (isPractised) {
      repository.progress[key] = WordProgress(
        wordId: 'run-id',
        exercise: ExerciseType.cards,
        halfPoints: 10,
        fullStreak: 2,
        dueDay: practiceDay(now) + 21,
        learnedAt: now,
      );
    }
    await tester.pumpWidget(
      LexiconApp(
        authRepository: fakeAuthRepository(),
        reviews: fakeReviews(),
        reminders: fakeReminders(),
        gapPreparation: fakePreparation(),
        practice: fakePractice(repository, () => now),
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
    await tester.tap(find.textContaining('run  /'));
    await tester.pumpAndSettle();
    return repository;
  }

  testWidgets('restarts a learned word after confirmation', (tester) async {
    final repository = await openWord(tester, isPractised: true);

    await tester.tap(find.byTooltip('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('I forgot this word'));
    await tester.pumpAndSettle();
    expect(repository.progress[key]!.halfPoints, 10);
    final confirm = find.widgetWithText(FilledButton, 'Start again');
    expect(tester.widget<FilledButton>(confirm).style, isNull);
    await tester.tap(find.text('Start again'));
    await tester.pumpAndSettle();

    expect(find.text('“run” will be practised from zero.'), findsOneWidget);
    final progress = repository.progress[key]!;
    expect(progress.halfPoints, 0);
    expect(progress.isLearned, isFalse);
    expect(progress.dueDay, practiceDay(now));
    expect(repository.events.single.result, ReviewResult.forgotten);
  });

  testWidgets('offers nothing to forget for a new word', (tester) async {
    await openWord(tester, isPractised: false);

    await tester.tap(find.byTooltip('More'));
    await tester.pumpAndSettle();

    expect(find.text('I forgot this word'), findsNothing);
    expect(find.text('Delete word'), findsOneWidget);
  });
}
