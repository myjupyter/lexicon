import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/source_context.dart';
import 'package:lexicon/ui/lexicon_app.dart';
import 'package:lexicon/ui/word_details/widgets/highlighted_text.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/fakes.dart';
import '../../../testing/sample_words.dart';

WordContext met(
  String id,
  String text, {
  String? translation,
  String? senseId,
  WordSpan span = const WordSpan(4, 8),
}) => WordContext(
  context: SourceContext(
    id: id,
    studiedLanguage: Language.en,
    nativeLanguage: Language.ru,
    text: text,
    translation: translation,
    createdAt: DateTime(2026),
  ),
  link: ContextLink(
    id: 'link-$id',
    wordId: 'run-id',
    contextId: id,
    spans: [span],
    senseId: senseId,
    matched: true,
  ),
);

void main() {
  const mark = 'Met in your text';
  const heading = 'From your texts';

  Future<void> openRun(WidgetTester tester, List<WordContext> texts) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final words = FakeWordRepository([twoSenseRun()]);
    await tester.pumpWidget(
      LexiconApp(
        authRepository: fakeAuthRepository(),
        reviews: fakeReviews(),
        reminders: fakeReminders(),
        gapPreparation: fakePreparation(),
        practice: fakePractice(),
        textTranslator: FakeTextTranslator(),
        draftRepository: fakeDrafts(),
        contextRepository: FakeContextRepository({'run-id': texts}),
        settingsRepository: fakeSettings(),
        languageRepository: fakeLanguages(),
        wordRepository: words,
        categoryRepository: FakeCategoryRepository(),
        emojiCatalog: FakeEmojiCatalog(),
        wordQueue: FakeWordQueue(words),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('run  /'));
    await tester.pumpAndSettle();
  }

  testWidgets('shows a whole text with the word highlighted', (tester) async {
    const text = 'She runs a shop. It is small. She likes it.';
    await openRun(tester, [
      met(
        'one',
        text,
        translation: 'Она держит магазин.',
        senseId: manageSense.id,
      ),
    ]);

    expect(find.text(heading), findsOneWidget);
    expect(find.text('Она держит магазин.'), findsOneWidget);
    final shown = tester.widget<RichText>(find.text(text, findRichText: true));
    final highlighted = <String>[];
    shown.text.visitChildren((span) {
      if (span case TextSpan(:final text?, style: TextStyle(color: _?))) {
        highlighted.add(text);
      }
      return true;
    });
    expect(highlighted, ['runs']);
    expect(find.text(mark), findsOneWidget);
    expect(
      find.ancestor(of: find.text(mark), matching: find.byType(Card)),
      findsOneWidget,
    );
  });

  testWidgets('styles a translation like an example translation', (
    tester,
  ) async {
    await openRun(tester, [
      met('one', 'She runs a shop.', translation: 'Она держит магазин.'),
    ]);

    final translation = find.text('Она держит магазин.');
    final theme = Theme.of(tester.element(translation));
    expect(
      tester.widget<Text>(translation).style?.color,
      theme.colorScheme.onSurfaceVariant,
    );
  });

  testWidgets('shows only the text without a translation', (tester) async {
    await openRun(tester, [met('one', 'She runs a shop.')]);

    final card = find.ancestor(
      of: find.text('She runs a shop.', findRichText: true),
      matching: find.byType(Card),
    );
    expect(
      find.descendant(of: card, matching: find.byType(Text)),
      findsOneWidget,
    );
  });

  List<Rect> highlights(WidgetTester tester) {
    final rects = <Rect>[];
    expect(
      find.byType(HighlightedText),
      paints..everything((method, arguments) {
        if (method == #drawRRect) {
          rects.add((arguments.first as RRect).outerRect);
        }
        return true;
      }),
    );
    return rects;
  }

  List<Rect> selectedBoxes(WidgetTester tester, String text, WordSpan span) {
    final paragraph = tester.renderObject<RenderParagraph>(
      find.text(text, findRichText: true),
    );
    return [
      for (final box in paragraph.getBoxesForSelection(
        TextSelection(baseOffset: span.start, extentOffset: span.end),
      ))
        box.toRect(),
    ];
  }

  void expectCovered(List<Rect> highlighted, List<Rect> boxes) {
    expect(highlighted, hasLength(boxes.length));
    for (final (index, box) in boxes.indexed) {
      expect(highlighted[index].expandToInclude(box), highlighted[index]);
    }
  }

  testWidgets('keeps a wrapping multi-word highlight on every line', (
    tester,
  ) async {
    const text =
        'She runs the little shop around the corner by the old bridge.';
    const span = WordSpan(4, 48);
    await openRun(tester, [met('one', text, span: span)]);
    tester.view.physicalSize = const Size(320, 2400);
    await tester.pumpAndSettle();

    final boxes = selectedBoxes(tester, text, span);
    expect(boxes.length, greaterThan(1));
    expectCovered(highlights(tester), boxes);
  });

  testWidgets('keeps the highlight in place with a large text scale', (
    tester,
  ) async {
    const text = 'She runs a shop.';
    await openRun(tester, [met('one', text)]);
    final before = highlights(tester).single;

    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();

    final after = highlights(tester);
    expect(after.single.height, greaterThan(before.height * 1.5));
    expectCovered(after, selectedBoxes(tester, text, const WordSpan(4, 8)));
  });

  testWidgets('shows every text of a word', (tester) async {
    await openRun(tester, [
      met('new', 'She runs a shop.'),
      met('old', 'She runs home.'),
    ]);

    expect(find.text('She runs a shop.', findRichText: true), findsOneWidget);
    expect(find.text('She runs home.', findRichText: true), findsOneWidget);
    expect(find.text(mark), findsNothing);
  });

  testWidgets('shows no text section for a typed word', (tester) async {
    await openRun(tester, const []);

    expect(find.text(heading), findsNothing);
    expect(find.text(mark), findsNothing);
  });
}
