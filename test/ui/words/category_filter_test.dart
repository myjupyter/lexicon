import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/domain/models/category.dart';
import 'package:lexicon/domain/use_cases/word_queue.dart';
import 'package:lexicon/ui/lexicon_app.dart';
import 'package:lexicon/ui/words/widgets/add_button.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/fakes.dart';
import '../../../testing/sample_words.dart';

const food = Category(id: 'food', name: 'Food', icon: '🍎');
const travel = Category(id: 'travel', name: 'Travel');

void main() {
  late FakeCategoryRepository categories;
  late FakeWordQueue queue;
  late FakeWordRepository words;

  Future<void> openApp(WidgetTester tester) async {
    categories = FakeCategoryRepository(
      categories: [food, travel],
      assignments: {
        'run-id': {food.id},
      },
    );
    words = FakeWordRepository([englishReceive(), russianRun()], categories);
    queue = FakeWordQueue(words);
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
        wordQueue: queue,
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> openFilter(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Filter'));
    await tester.pumpAndSettle();
  }

  Future<void> choose(WidgetTester tester, String label) async {
    await openFilter(tester);
    await tester.tap(find.widgetWithText(ListTile, label));
    await tester.pumpAndSettle();
    if (label != 'All words') {
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
    }
  }

  final run = find.textContaining('run  /');
  final receive = find.textContaining('receive  /');

  Finder count(String label, String value) => find.descendant(
    of: find.widgetWithText(ListTile, label),
    matching: find.text(value),
  );

  testWidgets('starts with all words and shows counts', (tester) async {
    await openApp(tester);
    expect(run, findsOneWidget);
    expect(receive, findsOneWidget);

    await openFilter(tester);

    expect(count('All words', '2'), findsOneWidget);
    expect(count('🍎 Food', '1'), findsOneWidget);
    expect(count('Travel', '0'), findsOneWidget);
  });

  testWidgets('lists only the words of the chosen category', (tester) async {
    await openApp(tester);

    await choose(tester, '🍎 Food');
    expect(run, findsOneWidget);
    expect(receive, findsNothing);

    await choose(tester, 'All words');
    expect(receive, findsOneWidget);
  });

  testWidgets('lists words from any of several categories', (tester) async {
    await openApp(tester);
    await categories.assign('receive-id', travel.id);

    await choose(tester, '🍎 Food');
    await choose(tester, 'Travel');
    expect(find.widgetWithText(ActionChip, '🍎 Food'), findsOneWidget);
    expect(find.widgetWithText(ActionChip, 'Travel'), findsOneWidget);
    expect(run, findsOneWidget);
    expect(receive, findsOneWidget);

    await choose(tester, '🍎 Food');
    expect(find.widgetWithText(ActionChip, '🍎 Food'), findsNothing);
    expect(find.widgetWithText(ActionChip, 'Travel'), findsOneWidget);
    expect(run, findsNothing);
    expect(receive, findsOneWidget);
  });

  testWidgets('the filter row starts at the left edge', (tester) async {
    await openApp(tester);
    await choose(tester, '🍎 Food');

    expect(
      tester.getTopLeft(find.widgetWithText(ActionChip, '🍎 Food')).dx,
      closeTo(16, 2),
    );
  });

  testWidgets('shows no filter row without a filter', (tester) async {
    await openApp(tester);

    expect(find.byType(ActionChip), findsNothing);
  });

  testWidgets('a chosen category opens the filter', (tester) async {
    await openApp(tester);
    await choose(tester, '🍎 Food');

    await tester.tap(find.widgetWithText(ActionChip, '🍎 Food'));
    await tester.pumpAndSettle();

    expect(count('All words', '2'), findsOneWidget);
  });

  testWidgets('tells that a category has no words', (tester) async {
    await openApp(tester);

    await choose(tester, 'Travel');

    expect(find.text('No words yet in the category'), findsOneWidget);
    expect(find.text('Choose another category or show all.'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
  });

  testWidgets('tells that several categories have no words', (tester) async {
    await openApp(tester);
    await categories.unassign('run-id', food.id);

    await choose(tester, '🍎 Food');
    await choose(tester, 'Travel');

    expect(find.text('No words yet in these categories'), findsOneWidget);
  });

  testWidgets('shows all words from an empty category', (tester) async {
    await openApp(tester);
    await choose(tester, 'Travel');

    await tester.tap(find.text('Show all words'));
    await tester.pumpAndSettle();

    expect(run, findsOneWidget);
    expect(receive, findsOneWidget);
  });

  testWidgets('deleting the chosen category shows all words', (tester) async {
    await openApp(tester);
    await choose(tester, '🍎 Food');

    await openFilter(tester);
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Delete Food'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.byType(ActionChip), findsNothing);
    expect(run, findsOneWidget);
    expect(receive, findsOneWidget);
  });

  testWidgets('adding a word returns to all words', (tester) async {
    await openApp(tester);
    await choose(tester, 'Travel');
    queue.onAdd = (_) async => const AddedWord('new-id');

    await tester.tap(find.byType(AddButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'ship');
    await tester.pump();
    await tester.tap(find.text('Analyze'));
    await tester.pumpAndSettle();

    expect(find.byType(ActionChip), findsNothing);
    expect(run, findsOneWidget);
    expect(receive, findsOneWidget);
  });

  testWidgets('creates a category from the filter with no words', (
    tester,
  ) async {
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
        wordRepository: FakeWordRepository(),
        categoryRepository: FakeCategoryRepository(),
        wordQueue: FakeWordQueue(),
      ),
    );
    await tester.pumpAndSettle();
    await openFilter(tester);
    expect(find.byTooltip('Search categories'), findsNothing);

    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Name'), 'Sport');
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(count('Sport', '0'), findsOneWidget);
  });

  testWidgets('an empty library stays so when a category is chosen', (
    tester,
  ) async {
    await openApp(tester);
    await choose(tester, 'Travel');

    await words.delete('run-id');
    await words.delete('receive-id');
    await tester.pumpAndSettle();

    expect(find.text('No words yet'), findsOneWidget);
  });

  testWidgets('searches categories by name', (tester) async {
    await openApp(tester);
    await openFilter(tester);
    expect(find.byType(TextField), findsNothing);
    await tester.tap(find.byTooltip('Search categories'));
    await tester.pumpAndSettle();
    Future<void> search(String query) async {
      await tester.enterText(find.byType(TextField), query);
      await tester.pumpAndSettle();
    }

    await search(' TRA ');
    expect(find.widgetWithText(ListTile, 'Travel'), findsOneWidget);
    expect(find.widgetWithText(ListTile, '🍎 Food'), findsNothing);

    await search('zzz');
    expect(find.text('No matching categories'), findsOneWidget);

    await tester.tap(find.byTooltip('Close search'));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNothing);
    expect(find.widgetWithText(ListTile, '🍎 Food'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Travel'), findsOneWidget);
  });
}
