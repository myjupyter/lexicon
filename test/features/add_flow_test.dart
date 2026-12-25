import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/app/lexicon_app.dart';
import 'package:lexicon/domain/analysis_result.dart';
import 'package:lexicon/features/add_word/add_word_sheet.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';
import '../support/sample_words.dart';

void main() {
  const duplicateNotice = 'This word is already in your dictionary.';

  Future<void> addWord(
    WidgetTester tester,
    FakeWordService service,
    String input,
  ) async {
    await tester.pumpWidget(
      LexiconApp(settingsService: fakeSettings(), wordService: service),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), input);
    await tester.pump();
    await tester.tap(find.text('Analyze'));
    await tester.pumpAndSettle();
  }

  testWidgets('a new word opens its details and joins the list', (
    tester,
  ) async {
    final service = FakeWordService()
      ..onAnalyze = (_) async => Analyzed(russianRun());

    await addWord(tester, service, 'ran');

    expect(find.byType(AddWordSheet), findsNothing);
    expect(find.text('Entered as “ran”'), findsOneWidget);
    expect(find.text(duplicateNotice), findsNothing);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.textContaining('run  /rʌn/'), findsOneWidget);
  });

  testWidgets('a duplicate opens the saved word with a notice', (tester) async {
    final service = FakeWordService([russianRun()])
      ..onAnalyze = (_) async => const AlreadySaved('run-id');

    await addWord(tester, service, 'run');

    expect(find.text('Entered as “ran”'), findsOneWidget);
    expect(find.text(duplicateNotice), findsOneWidget);
    expect(service.words, hasLength(1));
  });
}
