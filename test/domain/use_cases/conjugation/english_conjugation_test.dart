import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/domain/models/languages/en/conjugation.dart';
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
      '${tense.tab} ${tense.name}': tense.cells
          .map((cell) => cell.text)
          .toList(),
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
    expect(tenses['Present Simple'], ['walk', 'walk', 'walks', 'walk', 'walk']);
    expect(tenses['Present Continuous']!.first, 'am walking');
    expect(tenses['Past Perfect continuous']!.first, 'had been walking');
    expect(tenses['Future Simple']!.first, 'will walk');
    expect(tenses['Future Perfect']![2], 'will have walked');
    expect(
      tenses['Conditional Perfect continuous']!.first,
      'would have been walking',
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

    expect(tenses['Past Simple']![2], 'went');
    expect(tenses['Present Perfect']![2], 'has gone');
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

    expect(tenses['Present Simple']!.take(3), ['am', 'are', 'is']);
    expect(tenses['Past Simple']!.take(3), ['was', 'were', 'was']);
    expect(tenses['Future Simple']!.first, 'will be');
  });

  test('transcribes a form with its pronoun from the saved forms', () {
    final tenses = builder.build(
      lemma: 'go',
      transcription: '/ɡoʊ/',
      details: const GroupDetails(
        attributes: {'type': 'irregular'},
        forms: {
          'past': WordForm(text: 'went', transcription: '/wɛnt/'),
          'past_participle': WordForm(text: 'gone', transcription: '/ɡɔn/'),
          'third_person': WordForm(text: 'goes', transcription: '/ɡoʊz/'),
          'ing': WordForm(text: 'going', transcription: '/ˈɡoʊɪŋ/'),
        },
      ),
    );

    expect(tenses.first.persons, ['I', 'you', 'she', 'we', 'they']);
    expect(tenses.first.cells[2].transcription, '/ʃi ɡoʊz/');
    expect(tenses.last.cells.first.transcription, '/aɪ wʊd hæv bɪn ˈɡoʊɪŋ/');
  });

  test('keeps the particle of a phrasal verb in every tense', () {
    final tenses = build(
      'give up',
      details(
        type: 'irregular',
        past: 'gave up',
        participle: 'given up',
        thirdPerson: 'gives up',
        ing: 'giving up',
      ),
    );

    expect(tenses['Present Simple']!.take(3), [
      'give up',
      'give up',
      'gives up',
    ]);
    expect(tenses['Past Simple']!.first, 'gave up');
    expect(tenses['Present Perfect']![2], 'has given up');
    expect(tenses['Future Continuous']!.first, 'will be giving up');
  });

  test('conjugates a phrasal verb with be', () {
    final tenses = build(
      'be into',
      details(
        type: 'irregular',
        past: 'was into',
        participle: 'been into',
        thirdPerson: 'is into',
        ing: 'being into',
      ),
    );

    expect(tenses['Present Simple']!.take(3), [
      'am into',
      'are into',
      'is into',
    ]);
    expect(tenses['Past Simple']![1], 'were into');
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
