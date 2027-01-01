import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/practice.dart';
import 'package:lexicon/domain/models/word.dart';
import 'package:lexicon/ui/lexicon_app.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/fakes.dart';
import '../../../testing/sample_words.dart';

void main() {
  late FakePracticeRepository repository;

  Future<void> openPractice(
    WidgetTester tester, {
    List<Language> studied = const [Language.en],
  }) async {
    final words = FakeWordRepository([
      for (var i = 0; i < 12; i++) SavedWord(word: numberedWord(i)),
      frenchWord(),
    ]);
    repository = FakePracticeRepository(words);
    await tester.pumpWidget(
      LexiconApp(
        authRepository: fakeAuthRepository(),
        reviews: fakeReviews(),
        reminders: fakeReminders(),
        gapPreparation: fakePreparation(),
        practice: fakePractice(repository, () => DateTime(2026, 3, 10)),
        textTranslator: FakeTextTranslator(),
        draftRepository: fakeDrafts(),
        contextRepository: FakeContextRepository(),
        settingsRepository: fakeSettings(),
        languageRepository: fakeLanguages(studied),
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
  }

  bool isEnabled(WidgetTester tester, String label) => tester
      .widget<ButtonStyleButton>(
        find
            .ancestor(
              of: find.text(label).first,
              matching: find.bySubtype<ButtonStyleButton>(),
            )
            .first,
      )
      .enabled;

  testWidgets('sets the control check for every exercise', (tester) async {
    await openPractice(tester);

    await tester.tap(find.byTooltip('Check learned words'));
    await tester.pumpAndSettle();
    expect(find.text('After 30 days'), findsNothing);
    await tester.tap(find.text('Check learned words'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('After 60 days'));
    await tester.pumpAndSettle();

    expect(repository.savedCheckLearnedDays, 60);
  });

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('offers only the chosen exercises', (tester) async {
    await openPractice(tester);

    await tap(tester, find.byTooltip('Learning goal'));
    await tap(tester, find.widgetWithText(CheckboxListTile, 'Fill the gaps'));

    expect(repository.savedGoals[Language.en]!.exercises, {ExerciseType.cards});
    final last = tester.widget<CheckboxListTile>(
      find.widgetWithText(CheckboxListTile, 'Cards'),
    );
    expect(last.onChanged, isNull);

    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(find.text('Fill the gaps'), findsNothing);
    expect(find.text('0 of 10'), findsOneWidget);
  });

  testWidgets('sets the extra repetitions', (tester) async {
    await openPractice(tester);

    await tap(tester, find.byTooltip('Learning goal'));
    expect(find.textContaining('days apart'), findsOneWidget);
    await tap(tester, find.widgetWithText(ChoiceChip, '2'));

    expect(repository.savedGoals[Language.en]!.extraRepetitions, 2);
  });

  testWidgets('asks before senses return to learning', (tester) async {
    await openPractice(tester);
    repository.savedGoals[Language.en] = const LearningGoal(
      exercises: {ExerciseType.cards},
    );
    repository.progress['word-0-sense'] = SenseProgress(
      senseId: 'word-0-sense',
      score: 6,
      fullStreak: 2,
      dueDay: 0,
      learnedAt: DateTime(2026),
    );
    final gaps = find.widgetWithText(CheckboxListTile, 'Fill the gaps');

    await tap(tester, find.byTooltip('Learning goal'));
    await tap(tester, gaps);
    expect(
      find.text('1 learned meaning will return to learning.'),
      findsOneWidget,
    );
    await tap(tester, find.text('Cancel'));
    expect(tester.widget<CheckboxListTile>(gaps).value, isFalse);
    expect(repository.progress['word-0-sense']!.isLearned, isTrue);

    await tap(tester, gaps);
    await tap(tester, find.text('Change'));

    expect(tester.widget<CheckboxListTile>(gaps).value, isTrue);
    expect(repository.progress['word-0-sense']!.isLearned, isFalse);
  });

  testWidgets('shows today of the active language', (tester) async {
    await openPractice(tester);

    expect(find.text('Cards'), findsOneWidget);
    expect(find.text('Fill the gaps'), findsOneWidget);
    expect(find.text('0 of 10'), findsNWidgets(2));
    expect(isEnabled(tester, 'Start'), isTrue);
    expect(isEnabled(tester, 'Another portion'), isTrue);
    expect(isEnabled(tester, 'Repeat practised'), isFalse);
  });

  testWidgets('counts the words of French separately', (tester) async {
    await openPractice(tester, studied: [Language.fr]);

    expect(find.text('0 of 10'), findsNWidgets(2));
    expect(isEnabled(tester, 'Start'), isTrue);
  });
}
