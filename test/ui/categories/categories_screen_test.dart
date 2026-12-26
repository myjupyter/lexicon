import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/data/repositories/category_repository.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/category.dart';
import 'package:lexicon/ui/categories/widgets/categories_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/fakes.dart';

const food = Category(id: 'food', name: 'Food', icon: '🍎');
const meals = Category(id: 'meals', name: 'Еда');

void main() {
  Future<void> open(
    WidgetTester tester,
    FakeCategoryRepository categories,
  ) async {
    await tester.pumpWidget(
      RepositoryProvider<CategoryRepository>.value(
        value: categories,
        child: MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.push(
                context,
                CategoriesScreen.route(context, Language.en),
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

  Future<void> save(WidgetTester tester, {String? name, String? icon}) async {
    if (name != null) {
      await tester.enterText(find.widgetWithText(TextField, 'Name'), name);
    }
    if (icon != null) {
      await tester.enterText(
        find.widgetWithText(TextField, 'Emoji Icon (optional)'),
        icon,
      );
    }
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
  }

  testWidgets('creates categories with and without an icon', (tester) async {
    await open(tester, FakeCategoryRepository());
    expect(find.text('No categories yet'), findsOneWidget);

    await tester.tap(find.byTooltip('New category'));
    await tester.pumpAndSettle();
    await save(tester, name: 'Food', icon: '🍎');
    await tester.tap(find.byTooltip('New category'));
    await tester.pumpAndSettle();
    await save(tester, name: 'Travel');

    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('🍎 Food'), findsOneWidget);
    expect(find.text('Travel'), findsOneWidget);
  });

  testWidgets('is a dialog with a close button on desktop', (tester) async {
    await open(tester, FakeCategoryRepository());

    expect(find.byType(Dialog), findsOneWidget);
    await tester.tap(find.byType(CloseButton));
    await tester.pumpAndSettle();

    expect(find.byType(CategoriesScreen), findsNothing);
  }, variant: TargetPlatformVariant.desktop());

  testWidgets('limits the icon to one emoji', (tester) async {
    final categories = FakeCategoryRepository();
    await open(tester, categories);

    await tester.tap(find.byTooltip('New category'));
    await tester.pumpAndSettle();
    await save(tester, name: 'Family', icon: '👨‍👩‍👧🍎');

    expect(categories.categories.single.icon, '👨‍👩‍👧');
  });

  testWidgets('tells that a name is taken', (tester) async {
    final categories = FakeCategoryRepository(categories: [meals]);
    await open(tester, categories);

    await tester.tap(find.byTooltip('New category'));
    await tester.pumpAndSettle();
    await save(tester, name: 'еда');

    expect(find.text('This name is taken.'), findsOneWidget);
    expect(categories.categories, [meals]);

    await tester.enterText(find.widgetWithText(TextField, 'Name'), 'еда 2');
    await tester.pumpAndSettle();
    expect(find.text('This name is taken.'), findsNothing);
  });

  testWidgets('edits the name and icon', (tester) async {
    await open(tester, FakeCategoryRepository(categories: [food]));

    await tester.tap(find.text('🍎 Food'));
    await tester.pumpAndSettle();
    await save(tester, name: 'Kitchen', icon: '');

    expect(find.text('Kitchen'), findsOneWidget);
    expect(find.text('🍎 Food'), findsNothing);
  });

  Future<FakeCategoryRepository> answerDeletion(
    WidgetTester tester,
    String answer,
  ) async {
    final categories = FakeCategoryRepository(
      categories: [food],
      assignments: {
        for (var index = 0; index < 23; index++) 'word-$index': {food.id},
      },
    );
    await open(tester, categories);
    await tester.tap(find.byTooltip('Delete Food'));
    await tester.pumpAndSettle();
    expect(
      find.text('23 words have this category. No words will be deleted.'),
      findsOneWidget,
    );
    await tester.tap(find.text(answer));
    await tester.pumpAndSettle();
    return categories;
  }

  testWidgets('confirming deletion removes the category', (tester) async {
    final categories = await answerDeletion(tester, 'Delete');

    expect(categories.categories, isEmpty);
    expect(find.text('🍎 Food'), findsNothing);
  });

  testWidgets('cancelling deletion changes nothing', (tester) async {
    final categories = await answerDeletion(tester, 'Cancel');

    expect(categories.categories, [food]);
    expect(categories.assignments, hasLength(23));
    expect(find.text('23 words'), findsOneWidget);
  });

  testWidgets('searches categories on the screen', (tester) async {
    await open(tester, FakeCategoryRepository(categories: [food, meals]));

    await tester.tap(find.byTooltip('Search categories'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'ЕД');
    await tester.pumpAndSettle();

    expect(find.text('Еда'), findsOneWidget);
    expect(find.text('🍎 Food'), findsNothing);
  });
}
