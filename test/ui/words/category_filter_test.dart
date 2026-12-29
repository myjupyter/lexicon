import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/domain/models/category.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/use_cases/word_queue.dart';
import 'package:lexicon/ui/categories/widgets/category_window.dart';
import 'package:lexicon/ui/categories/widgets/category_dialog.dart';
import 'package:lexicon/ui/lexicon_app.dart';
import 'package:lexicon/ui/words/widgets/add_button.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/fakes.dart';
import '../../../testing/sample_words.dart';
import '../../../testing/window.dart';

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
        emojiCatalog: FakeEmojiCatalog(),
        wordQueue: queue,
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> openFilter(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Filter'));
    await tester.pumpAndSettle();
  }

  Future<void> choose(WidgetTester tester, String name) async {
    await tester.tap(find.widgetWithText(ChoiceChip, name));
    await tester.pumpAndSettle();
  }

  Finder chip(String label) => find.widgetWithText(ChoiceChip, label);

  bool isActive(WidgetTester tester, String label) =>
      tester.widget<ChoiceChip>(chip(label)).selected;

  final run = find.textContaining('run  /');
  final receive = find.textContaining('receive  /');

  Finder row(String label) => find.widgetWithText(CheckboxListTile, label);

  Finder count(String label, String value) =>
      find.descendant(of: row(label), matching: find.text(value));

  bool isChecked(WidgetTester tester, String label) =>
      tester.widget<CheckboxListTile>(row(label)).value!;

  Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  group('the category window', () {
    Future<void> open(WidgetTester tester) async {
      setWindowSize(tester, narrowWindow);
      await openApp(tester);
      await openFilter(tester);
    }

    testWidgets('shows all words checked and the counts', (tester) async {
      await open(tester);

      expect(isChecked(tester, 'All words'), isTrue);
      expect(count('All words', '2'), findsOneWidget);
      expect(count('🍎 Food', '1'), findsOneWidget);
      expect(count('Travel', '0'), findsOneWidget);
    });

    testWidgets('applies the selection on Show words only', (tester) async {
      await open(tester);

      await tapAndSettle(tester, row('🍎 Food'));
      expect(isChecked(tester, 'All words'), isFalse);
      expect(receive, findsOneWidget);

      await tapAndSettle(tester, find.text('Show words'));

      expect(find.byType(CategoryWindow), findsNothing);
      expect(isActive(tester, 'Food'), isTrue);
      expect(run, findsOneWidget);
      expect(receive, findsNothing);
    });

    for (final (way, close) in <(String, Future<void> Function(WidgetTester))>[
      ('the cross', (tester) => tester.tap(find.byTooltip('Close'))),
      ('a tap outside', (tester) => tester.tapAt(const Offset(10, 10))),
      (
        'a swipe',
        (tester) =>
            tester.fling(find.text('Categories'), const Offset(0, 600), 2000),
      ),
    ]) {
      testWidgets('discards the selection on $way', (tester) async {
        await open(tester);
        await tapAndSettle(tester, row('🍎 Food'));

        await close(tester);
        await tester.pumpAndSettle();

        expect(find.byType(CategoryWindow), findsNothing);
        expect(isActive(tester, 'All'), isTrue);
        expect(receive, findsOneWidget);
        await openFilter(tester);
        expect(isChecked(tester, '🍎 Food'), isFalse);
      });
    }

    testWidgets('starts from the applied filter', (tester) async {
      setWindowSize(tester, narrowWindow);
      await openApp(tester);
      await choose(tester, 'Travel');

      await openFilter(tester);

      expect(isChecked(tester, 'Travel'), isTrue);
      expect(isChecked(tester, '🍎 Food'), isFalse);
      expect(isChecked(tester, 'All words'), isFalse);
    });

    testWidgets('unchecks everything for All words and stays open', (
      tester,
    ) async {
      await open(tester);
      await tapAndSettle(tester, row('🍎 Food'));
      await tapAndSettle(tester, row('Travel'));

      await tapAndSettle(tester, row('All words'));

      expect(isChecked(tester, 'All words'), isTrue);
      expect(isChecked(tester, '🍎 Food'), isFalse);
      expect(isChecked(tester, 'Travel'), isFalse);
      expect(find.byType(CategoryWindow), findsOneWidget);
    });

    testWidgets('keeps the selection when a category is created', (
      tester,
    ) async {
      await open(tester);
      await tapAndSettle(tester, row('🍎 Food'));

      await tapAndSettle(tester, find.text('New category'));
      await tester.enterText(
        find.descendant(
          of: find.byType(CategoryDialog),
          matching: find.byType(TextField),
        ),
        'Sport',
      );
      await tester.pump();
      await tapAndSettle(tester, find.text('Save'));

      expect(isChecked(tester, '🍎 Food'), isTrue);
      expect(isChecked(tester, 'Sport'), isFalse);
    });

    testWidgets('applies a checked category hidden by the search', (
      tester,
    ) async {
      await open(tester);
      await tapAndSettle(tester, row('🍎 Food'));
      await tester.enterText(
        find.widgetWithText(TextField, 'Search categories'),
        'tra',
      );
      await tester.pumpAndSettle();
      expect(row('🍎 Food'), findsNothing);

      await tapAndSettle(tester, find.text('Show words'));

      expect(isActive(tester, 'Food'), isTrue);
      expect(receive, findsNothing);
    });
  });

  testWidgets('lists only the words of the chosen category', (tester) async {
    await openApp(tester);

    await choose(tester, 'Food');
    expect(run, findsOneWidget);
    expect(receive, findsNothing);

    await choose(tester, 'All');
    expect(receive, findsOneWidget);
  });

  testWidgets('lists words from any of several categories', (tester) async {
    await openApp(tester);
    await categories.assign('receive-id', travel.id);

    await choose(tester, 'Food');
    await choose(tester, 'Travel');
    expect(isActive(tester, 'Food'), isTrue);
    expect(isActive(tester, 'Travel'), isTrue);
    expect(run, findsOneWidget);
    expect(receive, findsOneWidget);

    await choose(tester, 'Food');
    expect(isActive(tester, 'Food'), isFalse);
    expect(isActive(tester, 'Travel'), isTrue);
    expect(run, findsNothing);
    expect(receive, findsOneWidget);
  });

  group('category chips', () {
    Future<void> tapChip(WidgetTester tester, String label) async {
      await tester.tap(chip(label));
      await tester.pumpAndSettle();
    }

    testWidgets('show All and then every name, without emoji', (tester) async {
      await openApp(tester);

      expect(
        [
          for (final each in tester.widgetList<ChoiceChip>(
            find.byType(ChoiceChip),
          ))
            (each.label as Text).data,
        ],
        ['All', 'Food', 'Travel'],
      );
      expect(isActive(tester, 'All'), isTrue);
      expect(run, findsOneWidget);
      expect(receive, findsOneWidget);
    });

    testWidgets('choose two categories at once', (tester) async {
      await openApp(tester);
      await categories.assign('receive-id', travel.id);

      await tapChip(tester, 'Food');
      await tapChip(tester, 'Travel');

      expect(isActive(tester, 'Food'), isTrue);
      expect(isActive(tester, 'Travel'), isTrue);
      expect(isActive(tester, 'All'), isFalse);
      expect(run, findsOneWidget);
      expect(receive, findsOneWidget);
    });

    testWidgets('return to All when the last one is unchosen', (tester) async {
      await openApp(tester);
      await tapChip(tester, 'Food');
      expect(receive, findsNothing);

      await tapChip(tester, 'Food');

      expect(isActive(tester, 'All'), isTrue);
      expect(receive, findsOneWidget);
    });

    testWidgets('are cleared by All', (tester) async {
      await openApp(tester);
      await tapChip(tester, 'Food');
      await tapChip(tester, 'Travel');

      await tapChip(tester, 'All');

      expect(isActive(tester, 'Food'), isFalse);
      expect(isActive(tester, 'Travel'), isFalse);
      expect(receive, findsOneWidget);
    });

    testWidgets('are absent without categories', (tester) async {
      await openApp(tester);

      await categories.delete(food.id);
      await categories.delete(travel.id);
      await tester.pumpAndSettle();

      expect(find.byType(ChoiceChip), findsNothing);
    });

    for (final device in [PointerDeviceKind.touch, PointerDeviceKind.mouse]) {
      testWidgets('scroll when dragged with a ${device.name}', (tester) async {
        setWindowSize(tester, narrowWindow);
        await openApp(tester);
        for (var index = 0; index < 8; index++) {
          await categories.create(
            language: Language.en,
            name: 'Category $index',
          );
        }
        await tester.pumpAndSettle();
        final start = tester.getTopLeft(chip('All')).dx;

        await tester.drag(chip('Food'), const Offset(-200, 0), kind: device);
        await tester.pumpAndSettle();

        expect(tester.getTopLeft(chip('All')).dx, lessThan(start));
      });
    }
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

    await choose(tester, 'Food');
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
    await choose(tester, 'Food');

    await openFilter(tester);
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Delete Food'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    expect(isActive(tester, 'All'), isTrue);
    expect(run, findsOneWidget);
    expect(receive, findsOneWidget);
  });

  testWidgets('adding a word returns to all words', (tester) async {
    await openApp(tester);
    await choose(tester, 'Travel');
    queue.onAdd = (_) async => const AddedWord('new-id');

    await tester.tap(find.byType(AddButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'ship');
    await tester.pump();
    await tester.tap(find.text('Analyze'));
    await tester.pumpAndSettle();

    expect(isActive(tester, 'All'), isTrue);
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
        emojiCatalog: FakeEmojiCatalog(),
        wordQueue: FakeWordQueue(),
      ),
    );
    await tester.pumpAndSettle();
    await openFilter(tester);
    expect(find.text('No categories yet'), findsOneWidget);

    await tester.tap(find.text('New category'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(
        of: find.byType(CategoryDialog),
        matching: find.byType(TextField),
      ),
      'Sport',
    );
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
}
