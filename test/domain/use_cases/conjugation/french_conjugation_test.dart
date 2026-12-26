import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/domain/models/conjugation.dart';
import 'package:lexicon/domain/models/languages/fr/conjugation.dart';
import 'package:lexicon/domain/models/word_group.dart';

void main() {
  const builder = FrenchConjugation();

  GroupDetails details(
    String participle, {
    String auxiliary = 'avoir',
    String pronominal = 'no',
  }) => GroupDetails(
    attributes: {'auxiliary': auxiliary, 'pronominal': pronominal},
    forms: {
      'past_participle': WordForm(
        text: participle,
        transcription: '/$participle/',
      ),
    },
  );

  ConjugationTables fetched({Set<String>? only}) => {
    for (final table in builder.requestedTables)
      table.key: [
        for (final person in table.persons)
          only == null || only.contains(person)
              ? WordForm(text: '$person ${table.key}')
              : absentForm,
      ],
  };

  Map<String, List<String>> build(GroupDetails details, {Set<String>? only}) =>
      {
        for (final tense in builder.build(
          lemma: 'verb',
          details: details,
          fetched: fetched(only: only),
        ))
          '${tense.tab} ${tense.name}': tense.cells
              .map((cell) => cell.text)
              .toList(),
      };

  test('builds compound tenses with avoir', () {
    final tenses = build(details('aimé'));

    expect(tenses['Indicative Passé composé'], [
      'j\'ai aimé',
      'as aimé',
      'a aimé',
      'avons aimé',
      'avez aimé',
      'ont aimé',
    ]);
    expect(tenses['Indicative Plus-que-parfait']!.first, 'j\'avais aimé');
    expect(tenses['Indicative Passé antérieur']!.first, 'j\'eus aimé');
    expect(tenses['Indicative Futur antérieur']!.first, 'j\'aurai aimé');
    expect(tenses['Conditional Passé']!.first, 'j\'aurais aimé');
    expect(tenses['Subjunctive Passé']!.first, 'j\'aie aimé');
    expect(tenses['Subjunctive Plus-que-parfait']!.first, 'j\'eusse aimé');
    expect(tenses['Imperative Passé'], ['aie aimé', 'ayons aimé', 'ayez aimé']);
    expect(tenses, hasLength(16));
  });

  test('pairs each simple tense with its compound tense', () {
    final tenses = builder.build(
      lemma: 'aimer',
      details: details('aimé'),
      fetched: fetched(),
    );

    expect(tenses.first.cells.first.text, 'present');
    expect(tenses.first.persons.first, 'je');
    expect(
      [for (final tense in tenses.take(2)) (tense.group, tense.name)],
      [('Présent', 'Présent'), ('Présent', 'Passé composé')],
    );
    expect(
      {for (final tense in tenses) tense.tab},
      ['Indicative', 'Conditional', 'Subjunctive', 'Imperative'],
    );
  });

  test('agrees the participle with être', () {
    final tenses = build(details('allé', auxiliary: 'être'));

    expect(tenses['Indicative Passé composé'], [
      'suis allé(e)',
      'es allé(e)',
      'est allé',
      'sommes allé(e)s',
      'êtes allé(e)(s)',
      'sont allés',
    ]);
    expect(tenses['Imperative Passé']!.first, 'sois allé(e)');
  });

  test('does not add a second plural s', () {
    final tenses = build(details('assis', auxiliary: 'être'));

    expect(tenses['Indicative Passé composé']!.sublist(3), [
      'sommes assis(e)',
      'êtes assis(e)',
      'sont assis',
    ]);
  });

  test('labels each auxiliary of a verb that takes either', () {
    final tenses = build(details('monté', auxiliary: 'both'));

    expect(tenses['Indicative Passé composé (avoir)']!.first, 'j\'ai monté');
    expect(tenses['Indicative Passé composé (être)']!.first, 'suis monté(e)');
  });

  test('uses être and reflexive pronouns for a pronominal verb', () {
    final tenses = build(details('souvenu', pronominal: 'yes'));

    expect(tenses['Indicative Passé composé'], [
      'me suis souvenu(e)',
      't\'es souvenu(e)',
      's\'est souvenu',
      'nous sommes souvenu(e)s',
      'vous êtes souvenu(e)(s)',
      'se sont souvenus',
    ]);
    expect(tenses['Indicative Plus-que-parfait']!.first, 'm\'étais souvenu(e)');
    expect(tenses, isNot(contains('Imperative Passé')));
  });

  test('shows only the persons of an impersonal verb', () {
    final tenses = build(details('fallu'), only: {'il'});

    expect(tenses['Indicative Présent'], ['', '', 'present', '', '', '']);
    expect(tenses['Indicative Passé composé'], ['', '', 'a fallu', '', '', '']);
    expect(tenses, isNot(contains('Imperative Présent')));
    expect(tenses, isNot(contains('Imperative Passé')));
  });

  test('leaves compound tenses out without a participle', () {
    final tenses = builder.build(
      lemma: 'gésir',
      details: const GroupDetails(
        attributes: {'auxiliary': 'avoir', 'pronominal': 'no'},
      ),
      fetched: fetched(),
    );

    expect(tenses, hasLength(8));
  });

  test('transcribes compound forms with elision and liaison', () {
    Map<String, List<String?>> sounds(GroupDetails details) => {
      for (final tense in builder.build(
        lemma: 'verb',
        details: details,
        fetched: fetched(),
      ))
        tense.name: [for (final cell in tense.cells) cell.transcription],
    };

    final avoir = sounds(details('e.me'))['Passé composé']!;
    final pronominal = sounds(
      details('suv.ny', pronominal: 'yes'),
    )['Passé composé']!;

    expect(avoir[0], '/ʒe e.me/');
    expect(avoir[3], '/nu.z‿a.vɔ̃ e.me/');
    expect(pronominal[1], '/ty tɛ suv.ny/');
    expect(pronominal[4], '/vu vu.z‿ɛt suv.ny/');
  });

  Tense compoundOf(List<Tense> tenses) =>
      tenses.firstWhere((tense) => tense.name == 'Passé composé');

  test('keeps the preposition of a verb in compound tenses', () {
    for (final participle in ['pensé', 'pensé à']) {
      final tenses = builder.build(
        lemma: 'penser à',
        transcription: '/pɑ̃.se a/',
        details: details(participle),
        fetched: fetched(),
      );

      expect(compoundOf(tenses).cells.first.text, 'j\'ai pensé à');
      expect(compoundOf(tenses).cells.first.transcription, endsWith(' a/'));
      expect(tenses.last.cells.first.text, 'aie pensé à');
    }
  });

  test('keeps the preposition of a pronominal verb', () {
    final tenses = builder.build(
      lemma: 'se souvenir de',
      details: details('souvenu', pronominal: 'yes'),
      fetched: fetched(),
    );

    expect(compoundOf(tenses).cells.first.text, 'me suis souvenu(e) de');
  });

  test('takes the pronoun before an infinitive for no preposition', () {
    final tenses = builder.build(
      lemma: 's\'en aller',
      details: details('allé', pronominal: 'yes'),
      fetched: fetched(),
    );

    expect(compoundOf(tenses).cells.first.text, 'me suis allé(e)');
  });
}
