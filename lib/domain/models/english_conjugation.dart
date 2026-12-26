import 'conjugation.dart';
import 'word_group.dart';

const _persons = ['I', 'you', 'she', 'we', 'they'];
const _requiredForms = ['past', 'past_participle', 'third_person', 'ing'];

const _be = {
  'present': ['am', 'are', 'is', 'are', 'are'],
  'past': ['was', 'were', 'was', 'were', 'were'],
};

const _have = {
  'present': ['have', 'have', 'has', 'have', 'have'],
  'past': ['had', 'had', 'had', 'had', 'had'],
};

class EnglishConjugation extends ConjugationBuilder {
  const EnglishConjugation();

  @override
  List<TableSpec> get requestedTables => const [];

  @override
  bool covers(GroupDetails details) =>
      details.attributes['type'] != 'modal' &&
      _requiredForms.every(details.forms.containsKey);

  @override
  List<Tense> build({
    required String lemma,
    required GroupDetails details,
    ConjugationTables fetched = const {},
  }) {
    if (!covers(details)) return const [];
    String form(String key) => details.forms[key]!.text;
    final ing = form('ing');
    final participle = form('past_participle');
    final present = lemma == 'be'
        ? _be['present']!
        : [
            for (final person in _persons)
              person == 'she' ? form('third_person') : lemma,
          ];
    final past = lemma == 'be'
        ? _be['past']!
        : [for (final _ in _persons) form('past')];

    List<String> every(String verb) => [for (final _ in _persons) verb];
    List<Tense> tenses(
      String tab,
      String group,
      List<(String, List<String>, String)> columns,
    ) => [
      for (final (name, verbs, rest) in columns)
        Tense(
          tab: tab,
          group: group,
          name: name,
          cells: [
            for (final (index, person) in _persons.indexed)
              '$person ${verbs[index]}$rest',
          ],
        ),
    ];
    List<Tense> modal(String tab, String auxiliary) => [
      ...tenses(tab, 'Simple', [
        ('Simple', every(auxiliary), ' $lemma'),
        ('Continuous', every(auxiliary), ' be $ing'),
      ]),
      ...tenses(tab, 'Perfect', [
        ('Perfect', every(auxiliary), ' have $participle'),
        ('Perfect continuous', every(auxiliary), ' have been $ing'),
      ]),
    ];

    return [
      ...tenses('Present', 'Simple', [
        ('Simple', present, ''),
        ('Continuous', _be['present']!, ' $ing'),
      ]),
      ...tenses('Present', 'Perfect', [
        ('Perfect', _have['present']!, ' $participle'),
        ('Perfect continuous', _have['present']!, ' been $ing'),
      ]),
      ...tenses('Past', 'Simple', [
        ('Simple', past, ''),
        ('Continuous', _be['past']!, ' $ing'),
      ]),
      ...tenses('Past', 'Perfect', [
        ('Perfect', _have['past']!, ' $participle'),
        ('Perfect continuous', _have['past']!, ' been $ing'),
      ]),
      ...modal('Future', 'will'),
      ...modal('Conditional', 'would'),
    ];
  }
}
