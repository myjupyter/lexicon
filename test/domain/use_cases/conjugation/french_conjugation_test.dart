import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/domain/models/conjugation.dart';
import 'package:lexicon/domain/models/french_conjugation.dart';
import 'package:lexicon/domain/models/word_group.dart';

void main() {
  const builder = FrenchConjugation();

  GroupDetails details(
    String participle, {
    String auxiliary = 'avoir',
    String pronominal = 'no',
  }) => GroupDetails(
    attributes: {'auxiliary': auxiliary, 'pronominal': pronominal},
    forms: {'past_participle': WordForm(text: participle)},
  );

  ConjugationTables fetched({Set<String>? only}) => {
    for (final table in builder.requestedTables)
      table.key: [
        for (final person in table.persons)
          only == null || only.contains(person) ? '$person ${table.key}' : '',
      ],
  };

  Map<String, List<String>> build(GroupDetails details, {Set<String>? only}) =>
      {
        for (final tense in builder.build(
          lemma: 'verb',
          details: details,
          fetched: fetched(only: only),
        ))
          '${tense.tab} ${tense.name}': tense.cells,
      };

  test('builds compound tenses with avoir', () {
    final tenses = build(details('aimé'));

    expect(tenses['Indicative Passé composé'], [
      'j\'ai aimé',
      'tu as aimé',
      'il a aimé',
      'nous avons aimé',
      'vous avez aimé',
      'ils ont aimé',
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

    expect(tenses.first.cells.first, 'je present');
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
      'je suis allé(e)',
      'tu es allé(e)',
      'il est allé',
      'nous sommes allé(e)s',
      'vous êtes allé(e)(s)',
      'ils sont allés',
    ]);
    expect(tenses['Imperative Passé']!.first, 'sois allé(e)');
  });

  test('does not add a second plural s', () {
    final tenses = build(details('assis', auxiliary: 'être'));

    expect(tenses['Indicative Passé composé']!.sublist(3), [
      'nous sommes assis(e)',
      'vous êtes assis(e)',
      'ils sont assis',
    ]);
  });

  test('labels each auxiliary of a verb that takes either', () {
    final tenses = build(details('monté', auxiliary: 'both'));

    expect(tenses['Indicative Passé composé (avoir)']!.first, 'j\'ai monté');
    expect(
      tenses['Indicative Passé composé (être)']!.first,
      'je suis monté(e)',
    );
  });

  test('uses être and reflexive pronouns for a pronominal verb', () {
    final tenses = build(details('souvenu', pronominal: 'yes'));

    expect(tenses['Indicative Passé composé'], [
      'je me suis souvenu(e)',
      'tu t\'es souvenu(e)',
      'il s\'est souvenu',
      'nous nous sommes souvenu(e)s',
      'vous vous êtes souvenu(e)(s)',
      'ils se sont souvenus',
    ]);
    expect(
      tenses['Indicative Plus-que-parfait']!.first,
      'je m\'étais souvenu(e)',
    );
    expect(tenses, isNot(contains('Imperative Passé')));
  });

  test('shows only the persons of an impersonal verb', () {
    final tenses = build(details('fallu'), only: {'il'});

    expect(tenses['Indicative Présent'], ['', '', 'il present', '', '', '']);
    expect(tenses['Indicative Passé composé'], [
      '',
      '',
      'il a fallu',
      '',
      '',
      '',
    ]);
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
}
