import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/domain/use_cases/word_queue.dart';
import 'package:lexicon/ui/add_word/widgets/add_word_sheet.dart';
import 'package:lexicon/ui/lexicon_app.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/fakes.dart';
import '../../../testing/sample_words.dart';

void main() {
  const duplicateNotice = 'This word is already in your dictionary.';

  Future<void> addWord(
    WidgetTester tester,
    FakeWordQueue queue,
    String input,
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
        wordRepository: queue.repository,
        categoryRepository: FakeCategoryRepository(),
        emojiCatalog: FakeEmojiCatalog(),
        wordQueue: queue,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, input);
    await tester.pump();
    await tester.tap(find.text('Analyze'));
    await tester.pumpAndSettle();
  }

  testWidgets('a new word closes the sheet and joins the list', (tester) async {
    final queue = FakeWordQueue();
    queue.onAdd = (_) async {
      queue.repository.add(russianRun());
      return const AddedWord('run-id');
    };

    await addWord(tester, queue, 'ran');

    expect(find.byType(AddWordSheet), findsNothing);
    expect(find.textContaining('run  /rʌn/'), findsOneWidget);
    expect(find.text(duplicateNotice), findsNothing);
  });

  testWidgets('a duplicate opens the saved word with a notice', (tester) async {
    final queue = FakeWordQueue(FakeWordRepository([russianRun()]))
      ..onAdd = (_) async => const AddedWord('run-id', wasAlreadySaved: true);

    await addWord(tester, queue, 'run');

    expect(find.text('Entered as “ran”'), findsOneWidget);
    expect(find.text(duplicateNotice), findsOneWidget);
    expect(queue.repository.words, hasLength(1));
  });

  testWidgets('adding without a key saves and offers settings', (tester) async {
    final queue = FakeWordQueue();
    queue.onAdd = (_) async {
      queue.repository.add(russianRun());
      return const AddedWord('run-id', needsApiKey: true);
    };

    await addWord(tester, queue, 'ran');
    expect(find.text('Add a Gemini API key'), findsOneWidget);

    await tester.tap(find.text('Open settings'));
    await tester.pumpAndSettle();
    expect(find.text('Google Gemini'), findsOneWidget);
    expect(queue.repository.words, hasLength(1));
  });
}
