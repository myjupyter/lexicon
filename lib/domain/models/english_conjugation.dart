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

    List<String> cells(List<String> verbs, [String rest = '']) => [
      for (final (index, person) in _persons.indexed)
        '$person ${verbs[index]}$rest',
    ];
    List<String> every(String verb) => [for (final _ in _persons) verb];
    Tense tense(
      Mood mood,
      String name,
      List<String> verbs, [
      String rest = '',
    ]) => Tense(mood, name, cells(verbs, rest));
    List<Tense> modal(Mood mood, String prefix, String auxiliary) => [
      tense(mood, '$prefix simple', every(auxiliary), ' $lemma'),
      tense(mood, '$prefix continuous', every(auxiliary), ' be $ing'),
      tense(mood, '$prefix perfect', every(auxiliary), ' have $participle'),
      tense(
        mood,
        '$prefix perfect continuous',
        every(auxiliary),
        ' have been $ing',
      ),
    ];

    return [
      tense(Mood.indicative, 'Present simple', present),
      tense(Mood.indicative, 'Present continuous', _be['present']!, ' $ing'),
      tense(
        Mood.indicative,
        'Present perfect',
        _have['present']!,
        ' $participle',
      ),
      tense(
        Mood.indicative,
        'Present perfect continuous',
        _have['present']!,
        ' been $ing',
      ),
      tense(Mood.indicative, 'Past simple', past),
      tense(Mood.indicative, 'Past continuous', _be['past']!, ' $ing'),
      tense(Mood.indicative, 'Past perfect', _have['past']!, ' $participle'),
      tense(
        Mood.indicative,
        'Past perfect continuous',
        _have['past']!,
        ' been $ing',
      ),
      ...modal(Mood.indicative, 'Future', 'will'),
      ...modal(Mood.conditional, 'Conditional', 'would'),
    ];
  }
}
