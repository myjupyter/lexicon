import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/domain/models/category.dart';
import 'package:lexicon/domain/models/pipeline.dart';
import 'package:lexicon/domain/models/word.dart';
import 'package:lexicon/ui/lexicon_app.dart';
import 'package:lexicon/ui/words/widgets/word_tile.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/fakes.dart';
import '../../../testing/sample_words.dart';

const food = Category(id: 'food', name: 'Food', icon: '🍎');
const travel = Category(id: 'travel', name: 'Travel');

void main() {
  Future<void> openWord(
    WidgetTester tester,
    FakeCategoryRepository categories, {
    SavedWord? saved,
  }) async {
    final words = FakeWordRepository([saved ?? russianRun()]);
    await tester.pumpWidget(
      LexiconApp(
        authRepository: fakeAuthRepository(),
        reviews: fakeReviews(),
        reminders: fakeReminders(),
        gapPreparation: fakePreparation(),
        practice: fakePractice(),
        textTranslator: FakeTextTranslator(),
        contextRepository: FakeContextRepository(),
        settingsRepository: fakeSettings(),
        languageRepository: fakeLanguages(),
        wordRepository: words,
        categoryRepository: categories,
        wordQueue: FakeWordQueue(words),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(WordTile));
    await tester.pumpAndSettle();
  }

  Future<void> openSheet(WidgetTester tester) async {
    await tester.tap(find.widgetWithText(ActionChip, 'Categories'));
    await tester.pumpAndSettle();
  }

  Future<void> tapInSheet(WidgetTester tester, String label) async {
    await tester.tap(find.widgetWithText(CheckboxListTile, label));
    await tester.pumpAndSettle();
  }

  Finder chip(String label) => find.widgetWithText(Chip, label);

  testWidgets('adds several categories and removes one', (tester) async {
    final categories = FakeCategoryRepository(categories: [food, travel]);
    await openWord(tester, categories);
    await openSheet(tester);

    await tapInSheet(tester, '🍎 Food');
    await tapInSheet(tester, 'Travel');
    expect(chip('🍎 Food'), findsOneWidget);
    expect(chip('Travel'), findsOneWidget);

    await tapInSheet(tester, '🍎 Food');
    expect(chip('🍎 Food'), findsNothing);
    expect(chip('Travel'), findsOneWidget);
    expect(categories.assignments['run-id'], {travel.id});
  });

  testWidgets('a category created from the sheet is assigned', (tester) async {
    final categories = FakeCategoryRepository();
    await openWord(tester, categories);
    await openSheet(tester);

    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Name'), 'Sport');
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(chip('Sport'), findsOneWidget);
    expect(categories.assignments['run-id'], {categories.categories.single.id});
  });

  testWidgets('an unfinished word can be assigned', (tester) async {
    await openWord(
      tester,
      FakeCategoryRepository(categories: [food]),
      saved: unfilledWord(runState(PipelineStatus.pending)),
    );
    await openSheet(tester);

    await tapInSheet(tester, '🍎 Food');

    expect(chip('🍎 Food'), findsOneWidget);
  });

  testWidgets('searches categories in the sheet', (tester) async {
    await openWord(tester, FakeCategoryRepository(categories: [food, travel]));
    await openSheet(tester);
    await tester.tap(find.byTooltip('Search categories'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'foo');
    await tester.pumpAndSettle();

    expect(find.widgetWithText(CheckboxListTile, 'Travel'), findsNothing);
    await tapInSheet(tester, '🍎 Food');
    expect(chip('🍎 Food'), findsOneWidget);
  });

  testWidgets('many categories stay in one row', (tester) async {
    final many = [
      for (var index = 0; index < 20; index++)
        Category(id: '$index', name: 'Category $index'),
    ];
    await openWord(
      tester,
      FakeCategoryRepository(
        categories: many,
        assignments: {
          'run-id': {for (final category in many) category.id},
        },
      ),
    );

    expect(
      tester.getTopLeft(chip('Category 19')).dy,
      tester.getTopLeft(chip('Category 0')).dy,
    );
  });
}
