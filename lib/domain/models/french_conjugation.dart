import 'conjugation.dart';
import 'word_group.dart';

const _persons = ['je', 'tu', 'il', 'nous', 'vous', 'ils'];
const _imperativePersons = ['tu', 'nous', 'vous'];
const _imperative = 'imperatif';

const _tables = [
  _Table(
    'present',
    'présent de l\'indicatif',
    _persons,
    Mood.indicative,
    'Présent',
    'Passé composé',
  ),
  _Table(
    'imparfait',
    'imparfait de l\'indicatif',
    _persons,
    Mood.indicative,
    'Imparfait',
    'Plus-que-parfait',
  ),
  _Table(
    'passe_simple',
    'passé simple',
    _persons,
    Mood.indicative,
    'Passé simple',
    'Passé antérieur',
  ),
  _Table(
    'futur',
    'futur simple',
    _persons,
    Mood.indicative,
    'Futur simple',
    'Futur antérieur',
  ),
  _Table(
    'conditionnel',
    'conditionnel présent',
    _persons,
    Mood.conditional,
    'Présent',
    'Passé',
  ),
  _Table(
    'subjonctif_present',
    'subjonctif présent',
    _persons,
    Mood.subjunctive,
    'Présent',
    'Passé',
  ),
  _Table(
    'subjonctif_imparfait',
    'subjonctif imparfait',
    _persons,
    Mood.subjunctive,
    'Imparfait',
    'Plus-que-parfait',
  ),
  _Table(
    _imperative,
    'impératif présent',
    _imperativePersons,
    Mood.imperative,
    'Présent',
    'Passé',
  ),
];

const _auxiliaryForms = {
  'avoir': {
    'present': ['ai', 'as', 'a', 'avons', 'avez', 'ont'],
    'imparfait': ['avais', 'avais', 'avait', 'avions', 'aviez', 'avaient'],
    'passe_simple': ['eus', 'eus', 'eut', 'eûmes', 'eûtes', 'eurent'],
    'futur': ['aurai', 'auras', 'aura', 'aurons', 'aurez', 'auront'],
    'conditionnel': [
      'aurais', 'aurais', 'aurait', 'aurions', 'auriez', 'auraient', //
    ],
    'subjonctif_present': ['aie', 'aies', 'ait', 'ayons', 'ayez', 'aient'],
    'subjonctif_imparfait': [
      'eusse', 'eusses', 'eût', 'eussions', 'eussiez', 'eussent', //
    ],
    _imperative: ['aie', 'ayons', 'ayez'],
  },
  'être': {
    'present': ['suis', 'es', 'est', 'sommes', 'êtes', 'sont'],
    'imparfait': ['étais', 'étais', 'était', 'étions', 'étiez', 'étaient'],
    'passe_simple': ['fus', 'fus', 'fut', 'fûmes', 'fûtes', 'furent'],
    'futur': ['serai', 'seras', 'sera', 'serons', 'serez', 'seront'],
    'conditionnel': [
      'serais', 'serais', 'serait', 'serions', 'seriez', 'seraient', //
    ],
    'subjonctif_present': [
      'sois', 'sois', 'soit', 'soyons', 'soyez', 'soient', //
    ],
    'subjonctif_imparfait': [
      'fusse', 'fusses', 'fût', 'fussions', 'fussiez', 'fussent', //
    ],
    _imperative: ['sois', 'soyons', 'soyez'],
  },
};

const _reflexivePronouns = {
  'je': 'me',
  'tu': 'te',
  'il': 'se',
  'nous': 'nous',
  'vous': 'vous',
  'ils': 'se',
};

final _startsWithVowel = RegExp('^[aàâeéèêiîoôuûh]');

class _Table extends TableSpec {
  const _Table(
    super.key,
    super.name,
    super.persons,
    this.mood,
    this.label,
    this.compoundLabel,
  );

  final Mood mood;
  final String label;
  final String compoundLabel;
}

class FrenchConjugation extends ConjugationBuilder {
  const FrenchConjugation();

  @override
  List<TableSpec> get requestedTables => _tables;

  @override
  bool covers(GroupDetails details) => details.forms.isNotEmpty;

  @override
  List<Tense> build({
    required String lemma,
    required GroupDetails details,
    ConjugationTables fetched = const {},
  }) {
    final participle = details.forms['past_participle']?.text
        .split('/')
        .first
        .trim();
    final isPronominal = details.attributes['pronominal'] == 'yes';
    final auxiliaries = switch (details.attributes['auxiliary']) {
      _ when isPronominal => const ['être'],
      'both' => const ['avoir', 'être'],
      final auxiliary? => [auxiliary],
      null => const <String>[],
    };
    final existingPersons = {
      for (final table in _tables)
        if (table.key != _imperative)
          for (final (index, cell) in (fetched[table.key] ?? const []).indexed)
            if (cell.isNotEmpty) table.persons[index],
    };
    return [
      for (final mood in Mood.values)
        for (final table in _tables.where((table) => table.mood == mood)) ...[
          ?_tense(mood, table.label, fetched[table.key] ?? const []),
          if (participle != null)
            for (final auxiliary in auxiliaries)
              ?_tense(
                mood,
                auxiliaries.length == 1
                    ? table.compoundLabel
                    : '${table.compoundLabel} ($auxiliary)',
                table.key == _imperative
                    ? _compoundImperative(
                        auxiliary,
                        participle,
                        fetched[table.key] ?? const [],
                        isPronominal: isPronominal,
                      )
                    : _compound(
                        table,
                        auxiliary,
                        participle,
                        existingPersons,
                        isPronominal: isPronominal,
                      ),
              ),
        ],
    ];
  }

  Tense? _tense(Mood mood, String name, List<String> cells) {
    final existing = [
      for (final cell in cells)
        if (cell.isNotEmpty) cell,
    ];
    return existing.isEmpty ? null : Tense(mood, name, existing);
  }

  List<String> _compound(
    _Table table,
    String auxiliary,
    String participle,
    Set<String> existingPersons, {
    required bool isPronominal,
  }) => [
    for (final (index, person) in table.persons.indexed)
      if (existingPersons.contains(person))
        _withSubject(
          person,
          [
            if (isPronominal)
              _elided(
                _reflexivePronouns[person]!,
                _auxiliaryForms[auxiliary]![table.key]![index],
              )
            else
              _auxiliaryForms[auxiliary]![table.key]![index],
            _agreed(participle, person, auxiliary),
          ].join(' '),
        ),
  ];

  List<String> _compoundImperative(
    String auxiliary,
    String participle,
    List<String> simpleCells, {
    required bool isPronominal,
  }) => [
    if (!isPronominal)
      for (final (index, cell) in simpleCells.indexed)
        if (cell.isNotEmpty)
          '${_auxiliaryForms[auxiliary]![_imperative]![index]} '
              '${_agreed(participle, _imperativePersons[index], auxiliary)}',
  ];

  String _withSubject(String person, String rest) =>
      person == 'je' ? _elided(person, rest) : '$person $rest';

  String _elided(String pronoun, String next) =>
      pronoun.endsWith('e') && _startsWithVowel.hasMatch(next)
      ? '${pronoun.substring(0, pronoun.length - 1)}\'$next'
      : '$pronoun $next';

  String _agreed(String participle, String person, String auxiliary) {
    if (auxiliary != 'être') return participle;
    final plural = participle.endsWith('s') || participle.endsWith('x')
        ? ''
        : 's';
    return switch (person) {
      'je' || 'tu' => '$participle(e)',
      'il' => participle,
      'nous' => '$participle(e)$plural',
      'vous' => plural.isEmpty ? '$participle(e)' : '$participle(e)(s)',
      _ => '$participle$plural',
    };
  }
}
