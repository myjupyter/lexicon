import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/domain/models/category.dart';
import 'package:lexicon/domain/use_cases/word_queue.dart';
import 'package:lexicon/ui/lexicon_app.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/fakes.dart';
import '../../../testing/sample_words.dart';

const food = Category(id: 'food', name: 'Food', icon: '🍎');
const travel = Category(id: 'travel', name: 'Travel');

void main() {
  late FakeCategoryRepository categories;
  late FakeWordQueue queue;

  Future<void> openApp(WidgetTester tester) async {
    final words = FakeWordRepository([englishReceive(), russianRun()]);
    categories = FakeCategoryRepository(
      categories: [food, travel],
      assignments: {
        'run-id': {food.id},
      },
    );
    queue = FakeWordQueue(words);
    await tester.pumpWidget(
      LexiconApp(
        settingsRepository: fakeSettings(),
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

  testWidgets('tells that a category has no words', (tester) async {
    await openApp(tester);

    await choose(tester, 'Travel');

    expect(find.text('No words in this category yet.'), findsOneWidget);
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

    expect(find.widgetWithText(ActionChip, 'All words'), findsOneWidget);
    expect(run, findsOneWidget);
    expect(receive, findsOneWidget);
  });

  testWidgets('adding a word returns to all words', (tester) async {
    await openApp(tester);
    await choose(tester, 'Travel');
    queue.onAdd = (_) async => const AddedWord('new-id');

    await tester.tap(find.byTooltip('Add word'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'ship');
    await tester.pump();
    await tester.tap(find.text('Analyze'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(ActionChip, 'All words'), findsOneWidget);
    expect(run, findsOneWidget);
    expect(receive, findsOneWidget);
  });
}
