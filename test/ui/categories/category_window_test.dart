import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/ui/core/empty_state.dart';
import 'package:lexicon/data/repositories/category_repository.dart';
import 'package:lexicon/domain/models/category.dart';
import 'package:lexicon/domain/models/emoji_catalog.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/ui/categories/widgets/category_dialog.dart';
import 'package:lexicon/ui/categories/widgets/category_window.dart';
import 'package:lexicon/ui/categories/widgets/emoji_tile.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/fakes.dart';
import '../../../testing/window.dart';

const food = Category(id: 'food', name: 'Food', icon: '🍎');
const travel = Category(id: 'travel', name: 'Travel');

void main() {
  Future<void> open(
    WidgetTester tester,
    FakeCategoryRepository categories, {
    Size window = narrowWindow,
  }) async {
    setWindowSize(tester, window);
    await tester.pumpWidget(
      MultiRepositoryProvider(
        providers: [
          RepositoryProvider<CategoryRepository>.value(value: categories),
          RepositoryProvider<EmojiCatalog>.value(value: FakeEmojiCatalog()),
        ],
        child: MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => showCategoryWindow(
                context,
                language: Language.en,
                child: CategoryWindow(
                  selected: const {},
                  onToggle: (_, _) {},
                  confirmLabel: 'Done',
                  onConfirm: () {},
                ),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
  }

  FakeCategoryRepository twoCategories() => FakeCategoryRepository(
    categories: [food, travel],
    assignments: {
      'run-id': {food.id},
    },
  );

  final search = find.widgetWithText(TextField, 'Search categories');

  Finder row(String label) => find.widgetWithText(CheckboxListTile, label);

  testWidgets('is a bottom sheet below 600', (tester) async {
    await open(tester, twoCategories(), window: const Size(599, 800));

    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.byType(Dialog), findsNothing);
  });

  testWidgets('is a dialog from 600', (tester) async {
    await open(tester, twoCategories(), window: const Size(600, 800));

    expect(find.byType(Dialog), findsOneWidget);
    expect(find.byType(BottomSheet), findsNothing);
  });

  testWidgets('has tall extra bold window buttons', (tester) async {
    await open(tester, twoCategories());

    final button = find.widgetWithText(FilledButton, 'New category');
    final label = find.descendant(of: button, matching: find.byType(RichText));

    expect(tester.getSize(button).height, greaterThanOrEqualTo(48));
    expect(
      tester.widget<RichText>(label).text.style!.fontWeight,
      FontWeight.w800,
    );
  });

  testWidgets('lists categories with their word counts', (tester) async {
    await open(tester, twoCategories());

    for (final (label, count) in [('🍎 Food', '1'), ('Travel', '0')]) {
      expect(
        find.descendant(of: row(label), matching: find.text(count)),
        findsOneWidget,
      );
    }
  });

  testWidgets('a dialog closes with the cross', (tester) async {
    await open(tester, twoCategories(), window: desktopWindow);

    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    expect(find.byType(CategoryWindow), findsNothing);
  });

  FakeCategoryRepository manyCategories(int count) => FakeCategoryRepository(
    categories: [
      for (var index = 0; index < count; index++)
        Category(id: '$index', name: 'Category $index'),
    ],
  );

  double sheetHeight(WidgetTester tester) =>
      tester.getSize(find.byType(BottomSheet)).height;

  testWidgets('a sheet grows with its list up to a limit', (tester) async {
    final heights = <double>[];
    for (final count in [0, 2, 5, 30]) {
      await open(tester, manyCategories(count));
      heights.add(sheetHeight(tester));
      await tester.pumpWidget(const SizedBox());
    }

    expect(heights[0], lessThan(heights[1]));
    expect(heights[1], lessThan(heights[2]));
    expect(heights[2], lessThan(heights[3]));
    expect(heights[3], lessThan(narrowWindow.height));
  });

  for (final (name, count) in [('empty', 0), ('short', 2), ('long', 30)]) {
    testWidgets(
      'a sheet with an $name list closes with a swipe down',
      (tester) async {
        await open(tester, manyCategories(count));
        expect(find.byTooltip('Close'), findsNothing);
        final list = count == 0
            ? find.text('No categories yet')
            : find.text('Category 1');

        await tester.fling(list, const Offset(0, 500), 1500);
        await tester.pumpAndSettle();

        expect(find.byType(CategoryWindow), findsNothing);
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.android,
        TargetPlatform.iOS,
      }),
    );
  }

  testWidgets('a long list scrolls back without closing', (tester) async {
    await open(tester, manyCategories(30));
    await tester.drag(find.text('Category 5'), const Offset(0, -300));
    await tester.pumpAndSettle();

    await tester.drag(find.text('Category 8'), const Offset(0, 150));
    await tester.pumpAndSettle();

    expect(find.byType(CategoryWindow), findsOneWidget);
  });

  testWidgets('narrows the list by part of a name', (tester) async {
    await open(tester, twoCategories());

    await tester.enterText(search, ' TRA ');
    await tester.pumpAndSettle();

    expect(row('Travel'), findsOneWidget);
    expect(row('🍎 Food'), findsNothing);
    expect(find.textContaining('+ Create'), findsNothing);
  });

  testWidgets('offers to create the name that nothing matches', (tester) async {
    final categories = twoCategories();
    await open(tester, categories);
    await tester.enterText(search, 'sport');
    await tester.pumpAndSettle();
    expect(find.text('No categories found'), findsOneWidget);
    expect(find.byType(EmptyState), findsOneWidget);

    await tester.tap(find.text('+ Create “sport”'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextField, 'sport'), findsNWidgets(2));
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(categories.categories.last.name, 'sport');
    expect(row('sport'), findsOneWidget);
  });

  testWidgets('offers a new category when there are none', (tester) async {
    await open(tester, FakeCategoryRepository());
    expect(find.text('No categories yet'), findsOneWidget);
    expect(find.byType(EmptyState), findsOneWidget);
    expect(search, findsNothing);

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

    expect(row('Sport'), findsOneWidget);
  });

  Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> edit(
    WidgetTester tester,
    FakeCategoryRepository categories,
  ) async {
    await open(tester, categories);
    await tapAndSettle(tester, find.text('Edit'));
  }

  final nameField = find.descendant(
    of: find.byType(CategoryDialog),
    matching: find.byType(TextField),
  );

  Finder tile(String glyph) => find.widgetWithText(EmojiTile, glyph);

  final noEmoji = find.ancestor(
    of: find.byIcon(Icons.block),
    matching: find.byType(EmojiTile),
  );

  bool isSelected(WidgetTester tester, Finder finder) =>
      tester.widget<EmojiTile>(finder).isSelected;

  Future<void> save(WidgetTester tester, {String? name, Finder? emoji}) async {
    if (name != null) {
      await tester.enterText(nameField, name);
      await tester.pump();
    }
    if (emoji != null) await tapAndSettle(tester, emoji);
    await tester.pump();
    await tapAndSettle(tester, find.text('Save'));
  }

  testWidgets('edit mode shows counts, edit and delete', (tester) async {
    await edit(tester, twoCategories());

    expect(find.text('Edit categories'), findsOneWidget);
    expect(find.byType(CheckboxListTile), findsNothing);
    expect(find.text('1'), findsOneWidget);
    expect(find.byTooltip('Edit Food'), findsOneWidget);
    expect(find.byTooltip('Delete Travel'), findsOneWidget);

    await tapAndSettle(tester, find.text('Done'));

    expect(row('🍎 Food'), findsOneWidget);
    expect(find.text('Edit categories'), findsNothing);
  });

  testWidgets('searches in edit mode', (tester) async {
    await edit(tester, twoCategories());

    await tester.enterText(search, 'tra');
    await tester.pumpAndSettle();

    expect(find.text('Travel'), findsOneWidget);
    expect(find.text('🍎 Food'), findsNothing);
  });

  testWidgets('a new category starts without emoji', (tester) async {
    await open(tester, FakeCategoryRepository());

    await tapAndSettle(tester, find.text('New category'));

    expect(find.text('Emoji (optional)'), findsOneWidget);
    for (final glyph in ['📚', '🏠', '🍎']) {
      expect(tile(glyph), findsOneWidget);
    }
    expect(isSelected(tester, noEmoji), isTrue);
    expect(find.text('0/30'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Save'))
          .onPressed,
      isNull,
    );
  });

  testWidgets('creates categories with and without emoji', (tester) async {
    final categories = FakeCategoryRepository();
    await open(tester, categories);

    await tapAndSettle(tester, find.text('New category'));
    await tester.enterText(nameField, 'travel');
    await tester.pumpAndSettle();
    expect(find.text('Suggested for “travel”'), findsOneWidget);
    expect(isSelected(tester, tile('✈️')), isTrue);
    await save(tester);
    await tapAndSettle(tester, find.text('New category'));
    await save(tester, name: 'Sport', emoji: noEmoji);

    expect(find.byType(AlertDialog), findsNothing);
    expect(row('✈️ travel'), findsOneWidget);
    expect(row('Sport'), findsOneWidget);
  });

  testWidgets('tells that a name is taken', (tester) async {
    final categories = FakeCategoryRepository(categories: [travel]);
    await open(tester, categories);

    await tapAndSettle(tester, find.text('New category'));
    await save(tester, name: 'travel');

    expect(find.text('This name is taken.'), findsOneWidget);
    expect(categories.categories, [travel]);

    await tester.enterText(nameField, 'travel 2');
    await tester.pumpAndSettle();
    expect(find.text('This name is taken.'), findsNothing);
  });

  testWidgets('edits the name and emoji', (tester) async {
    await edit(tester, FakeCategoryRepository(categories: [food]));

    await tapAndSettle(tester, find.byTooltip('Edit Food'));
    expect(find.text('Emoji'), findsOneWidget);
    expect(isSelected(tester, tile('🍎')), isTrue);
    await save(tester, name: 'Kitchen', emoji: noEmoji);

    expect(find.text('Kitchen'), findsOneWidget);
    expect(find.text('🍎 Food'), findsNothing);
  });

  testWidgets('keeps an icon saved before that is not offered', (tester) async {
    const family = Category(id: 'family', name: 'Family', icon: 'F');
    final categories = FakeCategoryRepository(categories: [family]);
    await edit(tester, categories);

    await tapAndSettle(tester, find.byTooltip('Edit Family'));
    expect(isSelected(tester, tile('F')), isTrue);
    await save(tester, name: 'Relatives');

    expect(categories.categories.single.icon, 'F');
  });

  Future<FakeCategoryRepository> answerDeletion(
    WidgetTester tester,
    String answer,
  ) async {
    final categories = twoCategories();
    await edit(tester, categories);
    await tapAndSettle(tester, find.byTooltip('Delete Food'));
    expect(find.text('Delete “Food”?'), findsOneWidget);
    expect(
      find.text('Words in this category will stay in All words.'),
      findsOneWidget,
    );
    await tapAndSettle(tester, find.text(answer));
    return categories;
  }

  testWidgets('confirming deletion removes the category', (tester) async {
    final categories = await answerDeletion(tester, 'Delete');

    expect(categories.categories, [travel]);
    expect(find.text('🍎 Food'), findsNothing);
  });

  testWidgets('shows deletion in the error color', (tester) async {
    await edit(tester, twoCategories());
    await tapAndSettle(tester, find.byTooltip('Delete Food'));

    final delete = find.widgetWithText(FilledButton, 'Delete');
    final colors = Theme.of(tester.element(delete)).colorScheme;

    expect(
      tester.widget<FilledButton>(delete).style?.backgroundColor?.resolve({}),
      colors.error,
    );
    final label = find.descendant(of: delete, matching: find.byType(RichText));
    expect(tester.widget<RichText>(label).text.style!.fontSize, 14);
  });

  testWidgets('cancelling deletion changes nothing', (tester) async {
    final categories = await answerDeletion(tester, 'Cancel');

    expect(categories.categories, [food, travel]);
    expect(categories.assignments['run-id'], {food.id});
  });
}
