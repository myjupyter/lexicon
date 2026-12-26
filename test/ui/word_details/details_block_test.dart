import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/language_profile.dart';
import 'package:lexicon/domain/models/part_of_speech.dart';
import 'package:lexicon/domain/models/word_group.dart';
import 'package:lexicon/ui/word_details/widgets/details_block.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('shows labels and keeps unknown stored codes as they are', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DetailsBlock(
            spec: profileFor(Language.en).detailsFor(PartOfSpeech.verb)!,
            details: const GroupDetails(
              attributes: {'transitivity': 'both', 'type': 'defective'},
              forms: {
                'past': WordForm(text: 'ran'),
                'gerund': WordForm(text: 'running'),
              },
            ),
          ),
        ),
      ),
    );

    expect(find.text('transitive and intransitive · defective'), findsOne);
    expect(find.text('Past'), findsOne);
    expect(find.text('gerund'), findsOne);
  });
}
