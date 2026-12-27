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
    Set<int>? weekdays,
  }) async {
    final words = FakeWordRepository([
      for (var i = 0; i < 12; i++) SavedWord(word: numberedWord(i)),
      frenchWord(),
    ]);
    repository = FakePracticeRepository(words);
    if (weekdays != null) {
      repository.schedules[(
        ExerciseType.cards,
        Language.en,
      )] = PracticeSchedule(
        exercise: ExerciseType.cards,
        language: Language.en,
        weekdays: weekdays,
      );
    }
    await tester.pumpWidget(
      LexiconApp(
        reviews: fakeReviews(),
        reminders: fakeReminders(),
        gapPreparation: fakePreparation(),
        practice: fakePractice(repository, () => DateTime(2026, 3, 10)),
        textTranslator: FakeTextTranslator(),
        contextRepository: FakeContextRepository(),
        settingsRepository: fakeSettings(),
        languageRepository: fakeLanguages(studied),
        wordRepository: words,
        categoryRepository: FakeCategoryRepository(),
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

  testWidgets('offers only extra practice on other days', (tester) async {
    await openPractice(tester, weekdays: {DateTime.monday});

    expect(find.text('No practice planned today'), findsOneWidget);
    expect(find.text('Start'), findsOneWidget);
    expect(isEnabled(tester, 'Another portion'), isTrue);
  });
}
