import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/app/lexicon_app.dart';

void main() {
  testWidgets('shows the word list placeholder', (tester) async {
    await tester.pumpWidget(const LexiconApp());

    expect(find.text('No words yet'), findsOneWidget);
  });
}
