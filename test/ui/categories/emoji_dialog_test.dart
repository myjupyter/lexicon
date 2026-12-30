import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/data/repositories/category_repository.dart';
import 'package:lexicon/domain/models/emoji_catalog.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/ui/categories/widgets/category_dialog.dart';
import 'package:lexicon/ui/categories/widgets/emoji_dialog.dart';
import 'package:lexicon/ui/categories/widgets/emoji_tile.dart';
import 'package:lexicon/ui/core/empty_state.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/fakes.dart';
import '../../../testing/window.dart';

void main() {
  Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Finder inChooser(Finder finder) =>
      find.descendant(of: find.byType(EmojiDialog), matching: finder);

  Finder chooserTile(String glyph) =>
      inChooser(find.widgetWithText(EmojiTile, glyph));

  Finder formTile(String glyph) => find.descendant(
    of: find.byType(CategoryDialog),
    matching: find.widgetWithText(EmojiTile, glyph),
  );

  bool isSelected(WidgetTester tester, Finder finder) =>
      tester.widget<EmojiTile>(finder).isSelected;

  Future<void> openChooser(WidgetTester tester, {String name = ''}) async {
    setWindowSize(tester, narrowWindow);
    await tester.pumpWidget(
      MultiRepositoryProvider(
        providers: [
          RepositoryProvider<CategoryRepository>.value(
            value: FakeCategoryRepository(),
          ),
          RepositoryProvider<EmojiCatalog>.value(value: FakeEmojiCatalog()),
        ],
        child: MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => CategoryDialog.show(
                context,
                language: Language.en,
                initialName: name,
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tapAndSettle(tester, find.text('Open'));
    await tapAndSettle(tester, find.byIcon(Icons.add));
  }

  testWidgets('lists the featured emoji first, then the rest', (tester) async {
    await openChooser(tester);

    expect(
      [
        for (final tile in tester.widgetList<EmojiTile>(
          inChooser(find.byType(EmojiTile)),
        ))
          (tile.child as Text).data,
      ],
      ['✈️', '🧳', '🗺️', '📚', '🏠', '🍎', '🦖'],
    );
  });

  testWidgets('selects the picked emoji in the form', (tester) async {
    await openChooser(tester);

    await tapAndSettle(tester, chooserTile('🦖'));

    expect(find.byType(EmojiDialog), findsNothing);
    expect(isSelected(tester, formTile('🦖')), isTrue);
  });

  for (final query in ['чемодан', 'luggage']) {
    testWidgets('finds the suitcase by "$query"', (tester) async {
      await openChooser(tester);

      await tester.enterText(inChooser(find.byType(TextField)), query);
      await tester.pumpAndSettle();

      expect(chooserTile('🧳'), findsOneWidget);
      expect(inChooser(find.byType(EmojiTile)), findsOneWidget);
    });
  }

  testWidgets('shows the empty state when nothing matches', (tester) async {
    await openChooser(tester);

    await tester.enterText(inChooser(find.byType(TextField)), 'zzz');
    await tester.pumpAndSettle();

    expect(
      inChooser(find.widgetWithText(EmptyState, 'No emoji found')),
      findsOneWidget,
    );
  });

  testWidgets('marks the current choice', (tester) async {
    await openChooser(tester, name: 'travel');

    expect(isSelected(tester, chooserTile('✈️')), isTrue);
    expect(isSelected(tester, chooserTile('🧳')), isFalse);
  });

  testWidgets('selects no emoji', (tester) async {
    await openChooser(tester, name: 'travel');

    await tapAndSettle(tester, inChooser(find.text('No emoji')));

    expect(find.byType(EmojiDialog), findsNothing);
    expect(isSelected(tester, formTile('✈️')), isFalse);
  });

  testWidgets('changes nothing on Cancel', (tester) async {
    await openChooser(tester, name: 'travel');

    await tapAndSettle(tester, inChooser(find.text('Cancel')));

    expect(find.byType(EmojiDialog), findsNothing);
    expect(isSelected(tester, formTile('✈️')), isTrue);
  });
}
