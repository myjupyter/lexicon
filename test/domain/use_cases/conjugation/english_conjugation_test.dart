import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/domain/models/english_conjugation.dart';
import 'package:lexicon/domain/models/word_group.dart';

void main() {
  const builder = EnglishConjugation();

  GroupDetails details({
    String type = 'regular',
    required String past,
    required String participle,
    required String thirdPerson,
    required String ing,
  }) => GroupDetails(
    attributes: {'type': type},
    forms: {
      'past': WordForm(text: past),
      'past_participle': WordForm(text: participle),
      'third_person': WordForm(text: thirdPerson),
      'ing': WordForm(text: ing),
    },
  );

  Map<String, List<String>> build(String lemma, GroupDetails details) => {
    for (final tense in builder.build(lemma: lemma, details: details))
      '${tense.tab} ${tense.name}': tense.cells,
  };

  test('builds every tense of a regular verb without a request', () {
    final tenses = build(
      'walk',
      details(
        past: 'walked',
        participle: 'walked',
        thirdPerson: 'walks',
        ing: 'walking',
      ),
    );

    expect(builder.requestedTables, isEmpty);
    expect(tenses, hasLength(16));
    expect(tenses['Present Simple'], [
      'I walk',
      'you walk',
      'she walks',
      'we walk',
      'they walk',
    ]);
    expect(tenses['Present Continuous']!.first, 'I am walking');
    expect(tenses['Past Perfect continuous']!.first, 'I had been walking');
    expect(tenses['Future Simple']!.first, 'I will walk');
    expect(tenses['Future Perfect']![2], 'she will have walked');
    expect(
      tenses['Conditional Perfect continuous']!.first,
      'I would have been walking',
    );
  });

  test('uses the saved forms of an irregular verb', () {
    final tenses = build(
      'go',
      details(
        type: 'irregular',
        past: 'went',
        participle: 'gone',
        thirdPerson: 'goes',
        ing: 'going',
      ),
    );

    expect(tenses['Past Simple']![2], 'she went');
    expect(tenses['Present Perfect']![2], 'she has gone');
  });

  test('conjugates be', () {
    final tenses = build(
      'be',
      details(
        type: 'irregular',
        past: 'was / were',
        participle: 'been',
        thirdPerson: 'is',
        ing: 'being',
      ),
    );

    expect(tenses['Present Simple']!.take(3), ['I am', 'you are', 'she is']);
    expect(tenses['Past Simple']!.take(3), ['I was', 'you were', 'she was']);
    expect(tenses['Future Simple']!.first, 'I will be');
  });

  test('does not cover a modal verb', () {
    final modal = details(
      type: 'modal',
      past: 'had to',
      participle: 'had to',
      thirdPerson: 'must',
      ing: 'having to',
    );

    expect(builder.covers(modal), isFalse);
    expect(builder.build(lemma: 'must', details: modal), isEmpty);
  });

  test('does not cover a verb without all its forms', () {
    expect(builder.covers(const GroupDetails()), isFalse);
  });
}
