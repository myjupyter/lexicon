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

import '../../../testing/chip_look.dart';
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
        draftRepository: fakeDrafts(),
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
    await tester.tap(find.byTooltip('Categories'));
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

  Future<void> choose(WidgetTester tester, String label) async {
    await openFilter(tester);
    await tapAndSettle(tester, row(label));
    await tapAndSettle(tester, find.text('Show words'));
  }

  Future<void> clear(WidgetTester tester) async {
    await openFilter(tester);
    await tapAndSettle(tester, find.text('Clear'));
  }

  Future<void> showAll(WidgetTester tester) =>
      tapAndSettle(tester, chip('All'));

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
      expect(chip('🍎 Food'), findsOneWidget);
      expect(run, findsOneWidget);
      expect(receive, findsNothing);
    });

    for (final (way, close) in <(String, Future<void> Function(WidgetTester))>[
      ('system back', (tester) => tester.binding.handlePopRoute()),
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

      expect(chip('🍎 Food'), findsOneWidget);
      expect(receive, findsNothing);
    });
  });

  testWidgets('lists only the words of the chosen category', (tester) async {
    await openApp(tester);

    await choose(tester, '🍎 Food');
    expect(run, findsOneWidget);
    expect(receive, findsNothing);

    await showAll(tester);
    expect(receive, findsOneWidget);
  });

  testWidgets('lists words from any of several categories', (tester) async {
    await openApp(tester);
    await categories.assign('receive-id', travel.id);

    await choose(tester, '🍎 Food');
    await choose(tester, 'Travel');
    expect(chip('🍎 Food'), findsOneWidget);
    expect(chip('Travel'), findsOneWidget);
    expect(run, findsOneWidget);
    expect(receive, findsOneWidget);

    await tapAndSettle(tester, chip('🍎 Food'));
    expect(isActive(tester, '🍎 Food'), isFalse);
    expect(isActive(tester, 'Travel'), isTrue);
    expect(run, findsNothing);
    expect(receive, findsOneWidget);
  });

  group('category chips', () {
    const anyOf = 'Any tag';
    const everyOf = 'Every tag';

    List<String?> labels(WidgetTester tester) => [
      for (final each in tester.widgetList<ChoiceChip>(find.byType(ChoiceChip)))
        (each.label as Text).data,
    ];

    Future<void> chooseBoth(WidgetTester tester) async {
      await openApp(tester);
      await categories.assign('receive-id', travel.id);
      await choose(tester, '🍎 Food');
      await choose(tester, 'Travel');
    }

    testWidgets('use the shared chip look', (tester) async {
      await chooseBoth(tester);

      expectSharedChipLook(tester, 'Travel', selected: true);
      expectSharedChipLook(tester, 'All', selected: false);
    });

    testWidgets('are only All while nothing is chosen', (tester) async {
      await openApp(tester);

      expect(labels(tester), ['All']);
      expect(isActive(tester, 'All'), isTrue);
    });

    testWidgets('show the chosen categories with their emoji', (tester) async {
      await openApp(tester);

      await choose(tester, '🍎 Food');

      expect(labels(tester), ['All', '🍎 Food']);
      expect(isActive(tester, '🍎 Food'), isTrue);
    });

    testWidgets('stay when All is tapped', (tester) async {
      await chooseBoth(tester);

      await showAll(tester);

      expect(labels(tester), ['All', '🍎 Food', 'Travel']);
      expect(isActive(tester, 'All'), isTrue);
      expect(isActive(tester, '🍎 Food'), isFalse);
      expect(run, findsOneWidget);
      expect(receive, findsOneWidget);
    });

    testWidgets('switch between categories', (tester) async {
      await chooseBoth(tester);
      await showAll(tester);

      await tapAndSettle(tester, chip('Travel'));

      expect(labels(tester), ['All', '🍎 Food', 'Travel']);
      expect(run, findsNothing);
      expect(receive, findsOneWidget);
    });

    testWidgets('stay when the last one is switched off', (tester) async {
      await openApp(tester);
      await choose(tester, '🍎 Food');

      await tapAndSettle(tester, chip('🍎 Food'));

      expect(labels(tester), ['All', '🍎 Food']);
      expect(isActive(tester, 'All'), isTrue);
    });

    testWidgets('are removed one by one in the window', (tester) async {
      await chooseBoth(tester);

      await choose(tester, '🍎 Food');

      expect(labels(tester), ['All', 'Travel']);
      expect(run, findsNothing);
    });

    testWidgets('are all removed by Clear in the window', (tester) async {
      await chooseBoth(tester);

      await clear(tester);

      expect(find.byType(CategoryWindow), findsNothing);
      expect(labels(tester), ['All']);
      expect(run, findsOneWidget);
      expect(receive, findsOneWidget);
    });

    testWidgets('are all removed by applying All words', (tester) async {
      await chooseBoth(tester);

      await choose(tester, 'All words');

      expect(labels(tester), ['All']);
    });

    testWidgets('offer a match mode for two active ones only', (tester) async {
      await openApp(tester);
      await choose(tester, '🍎 Food');
      expect(find.text(everyOf), findsNothing);

      await choose(tester, 'Travel');

      expect(find.text(anyOf), findsOneWidget);
      expect(find.text(everyOf), findsOneWidget);
    });

    testWidgets('list words in any or in every category', (tester) async {
      await chooseBoth(tester);
      await categories.assign('receive-id', food.id);
      await tester.pumpAndSettle();
      expect(run, findsOneWidget);
      expect(receive, findsOneWidget);

      await tapAndSettle(tester, find.text(everyOf));
      expect(run, findsNothing);
      expect(receive, findsOneWidget);

      await tapAndSettle(tester, find.text(anyOf));
      expect(run, findsOneWidget);
    });

    testWidgets('count the tags on the pinned button', (tester) async {
      await openApp(tester);
      Badge badge() => tester.widget<Badge>(find.byType(Badge));
      expect(badge().isLabelVisible, isFalse);

      await chooseBoth(tester);
      await showAll(tester);

      expect((badge().label! as Text).data, '2');
    });

    testWidgets(
      'are as tall as the categories button',
      (tester) async {
        await openApp(tester);
        double height(Finder of) => tester
            .getSize(find.descendant(of: of, matching: find.byType(Material)))
            .height;

        expect(height(find.byType(ActionChip)), height(chip('All')));
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.android,
        TargetPlatform.macOS,
      }),
    );

    testWidgets('slide under the button and the mode switch', (tester) async {
      setWindowSize(tester, const Size(700, 800));
      await openApp(tester);
      for (var index = 0; index < 4; index++) {
        await categories.create(language: Language.en, name: 'Category $index');
      }
      await tester.pumpAndSettle();
      await openFilter(tester);
      for (var index = 0; index < 4; index++) {
        await tapAndSettle(tester, row('Category $index'));
      }
      await tapAndSettle(tester, find.text('Show words'));
      final mode = tester.getRect(find.byType(SegmentedButton<bool>));
      final strip = find.ancestor(
        of: chip('All'),
        matching: find.byType(SingleChildScrollView),
      );
      final button = tester.getRect(find.byType(ActionChip));
      expect(tester.getRect(strip).left, button.left);
      expect(tester.getRect(strip).right, mode.right);
      expect(
        tester.getRect(chip('All')).left,
        greaterThanOrEqualTo(button.right),
      );

      await tester.drag(chip('Category 0'), const Offset(-2000, 0));
      await tester.pumpAndSettle();

      expect(
        tester.getRect(chip('Category 3')).right,
        lessThanOrEqualTo(mode.left),
      );
      expect(tester.getRect(chip('All')).left, lessThan(button.left));
    });

    for (final size in [narrowWindow, desktopWindow]) {
      testWidgets('start after the button at ${size.width}', (tester) async {
        setWindowSize(tester, size);
        await openApp(tester);
        double gap() =>
            tester.getRect(chip('All')).left -
            tester.getRect(find.byType(ActionChip)).right;
        expect(gap(), 8);

        await choose(tester, '🍎 Food');
        await choose(tester, 'Travel');

        expect(gap(), 8);
      });
    }

    testWidgets('keep the categories button when dragged', (tester) async {
      setWindowSize(tester, narrowWindow);
      await chooseBoth(tester);
      final button = tester.getTopLeft(find.byTooltip('Categories'));

      await tester.drag(chip('All'), const Offset(-200, 0));
      await tester.pumpAndSettle();

      expect(tester.getTopLeft(find.byTooltip('Categories')), button);
    });

    testWidgets('offer any tag when none has every one', (tester) async {
      await chooseBoth(tester);
      await tapAndSettle(tester, find.text(everyOf));
      expect(find.text('No words with every tag'), findsOneWidget);
      expect(
        find.text('No word is tagged both Food and Travel.'),
        findsOneWidget,
      );

      await tapAndSettle(tester, find.text('Show words with any tag'));

      expect(run, findsOneWidget);
      expect(receive, findsOneWidget);
    });

    testWidgets('leave only All without categories', (tester) async {
      await openApp(tester);

      await categories.delete(food.id);
      await categories.delete(travel.id);
      await tester.pumpAndSettle();

      expect(labels(tester), ['All']);
      expect(find.byTooltip('Categories'), findsOneWidget);
    });

    for (final device in [PointerDeviceKind.touch, PointerDeviceKind.mouse]) {
      testWidgets('scroll when dragged with a ${device.name}', (tester) async {
        setWindowSize(tester, narrowWindow);
        await openApp(tester);
        for (var index = 0; index < 4; index++) {
          await categories.create(
            language: Language.en,
            name: 'Category $index',
          );
        }
        await tester.pumpAndSettle();
        await openFilter(tester);
        for (var index = 0; index < 4; index++) {
          await tapAndSettle(tester, row('Category $index'));
        }
        await tapAndSettle(tester, find.text('Show words'));
        final start = tester.getTopLeft(chip('All')).dx;

        await tester.drag(
          chip('Category 0'),
          const Offset(-200, 0),
          kind: device,
        );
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

    await choose(tester, '🍎 Food');
    await choose(tester, 'Travel');

    expect(find.text('No words yet in these categories'), findsOneWidget);

    await tapAndSettle(tester, find.text('Every tag'));

    expect(find.text('No words with every tag'), findsOneWidget);
  });

  testWidgets('shows all words from an empty category', (tester) async {
    await openApp(tester);
    await choose(tester, 'Travel');

    await tester.tap(find.text('Show all words'));
    await tester.pumpAndSettle();

    expect(chip('Travel'), findsOneWidget);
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
        draftRepository: fakeDrafts(),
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
