import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/data/repositories/category_repository.dart';
import 'package:lexicon/domain/models/category.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/ui/categories/widgets/category_window.dart';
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
      RepositoryProvider<CategoryRepository>.value(
        value: categories,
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

  testWidgets('lists categories with their word counts', (tester) async {
    await open(tester, twoCategories());

    for (final (label, count) in [('🍎 Food', '1'), ('Travel', '0')]) {
      expect(
        find.descendant(of: row(label), matching: find.text(count)),
        findsOneWidget,
      );
    }
  });

  testWidgets('closes with the cross', (tester) async {
    await open(tester, twoCategories());

    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    expect(find.byType(CategoryWindow), findsNothing);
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
    expect(search, findsNothing);

    await tester.tap(find.text('New category'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Name'), 'Sport');
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(row('Sport'), findsOneWidget);
  });
}
