import 'package:lexicon/domain/models/conjugation.dart';
import 'package:lexicon/domain/models/word_group.dart';

const _persons = ['je', 'tu', 'il', 'nous', 'vous', 'ils'];
const _imperativePersons = ['tu', 'nous', 'vous'];
const _imperative = 'imperatif';

const _tables = [
  _Table(
    'present',
    'présent de l\'indicatif',
    _persons,
    'Indicative',
    'Présent',
    'Passé composé',
  ),
  _Table(
    'imparfait',
    'imparfait de l\'indicatif',
    _persons,
    'Indicative',
    'Imparfait',
    'Plus-que-parfait',
  ),
  _Table(
    'passe_simple',
    'passé simple',
    _persons,
    'Indicative',
    'Passé simple',
    'Passé antérieur',
  ),
  _Table(
    'futur',
    'futur simple',
    _persons,
    'Indicative',
    'Futur simple',
    'Futur antérieur',
  ),
  _Table(
    'conditionnel',
    'conditionnel présent',
    _persons,
    'Conditional',
    'Présent',
    'Passé',
  ),
  _Table(
    'subjonctif_present',
    'subjonctif présent',
    _persons,
    'Subjunctive',
    'Présent',
    'Passé',
  ),
  _Table(
    'subjonctif_imparfait',
    'subjonctif imparfait',
    _persons,
    'Subjunctive',
    'Imparfait',
    'Plus-que-parfait',
  ),
  _Table(
    _imperative,
    'impératif présent',
    _imperativePersons,
    'Imperative',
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

const _auxiliaryTranscriptions = {
  'avoir': {
    'present': ['e', 'a', 'a', 'a.vɔ̃', 'a.ve', 'ɔ̃'],
    'imparfait': ['a.vɛ', 'a.vɛ', 'a.vɛ', 'a.vjɔ̃', 'a.vje', 'a.vɛ'],
    'passe_simple': ['y', 'y', 'y', 'ym', 'yt', 'yʁ'],
    'futur': ['o.ʁe', 'o.ʁa', 'o.ʁa', 'o.ʁɔ̃', 'o.ʁe', 'o.ʁɔ̃'],
    'conditionnel': ['o.ʁɛ', 'o.ʁɛ', 'o.ʁɛ', 'o.ʁjɔ̃', 'o.ʁje', 'o.ʁɛ'],
    'subjonctif_present': ['ɛ', 'ɛ', 'ɛ', 'ɛ.jɔ̃', 'ɛ.je', 'ɛ'],
    'subjonctif_imparfait': ['ys', 'ys', 'y', 'y.sjɔ̃', 'y.sje', 'ys'],
    _imperative: ['ɛ', 'ɛ.jɔ̃', 'ɛ.je'],
  },
  'être': {
    'present': ['sɥi', 'ɛ', 'ɛ', 'sɔm', 'ɛt', 'sɔ̃'],
    'imparfait': ['e.tɛ', 'e.tɛ', 'e.tɛ', 'e.tjɔ̃', 'e.tje', 'e.tɛ'],
    'passe_simple': ['fy', 'fy', 'fy', 'fym', 'fyt', 'fyʁ'],
    'futur': ['sə.ʁe', 'sə.ʁa', 'sə.ʁa', 'sə.ʁɔ̃', 'sə.ʁe', 'sə.ʁɔ̃'],
    'conditionnel': [
      'sə.ʁɛ', 'sə.ʁɛ', 'sə.ʁɛ', 'sə.ʁjɔ̃', 'sə.ʁje', 'sə.ʁɛ', //
    ],
    'subjonctif_present': ['swa', 'swa', 'swa', 'swa.jɔ̃', 'swa.je', 'swa'],
    'subjonctif_imparfait': ['fys', 'fys', 'fy', 'fy.sjɔ̃', 'fy.sje', 'fys'],
    _imperative: ['swa', 'swa.jɔ̃', 'swa.je'],
  },
};

const _pronounTranscriptions = {
  'je': 'ʒə',
  'tu': 'ty',
  'il': 'il',
  'nous': 'nu',
  'vous': 'vu',
  'ils': 'il',
  'me': 'mə',
  'te': 'tə',
  'se': 'sə',
};

const _liaisonPronouns = {'nous', 'vous', 'ils'};

const _pronounsBeforeInfinitive = {'se', 's\'en', 's\'y'};

const _reflexivePronouns = {
  'je': 'me',
  'tu': 'te',
  'il': 'se',
  'nous': 'nous',
  'vous': 'vous',
  'ils': 'se',
};

typedef _Participle = ({WordForm form, WordForm? complement});

final _startsWithVowel = RegExp('^[aàâeéèêiîoôuûh]');

class _Table extends TableSpec {
  const _Table(
    super.key,
    super.name,
    super.persons,
    this.tab,
    this.label,
    this.compoundLabel,
  );

  final String tab;
  final String label;
  final String compoundLabel;
}

class FrenchConjugation extends ConjugationBuilder {
  const FrenchConjugation();

  @override
  List<TableSpec> get requestedTables => _tables;

  @override
  String get formRules => '''
- with the subject pronoun, elided where required ("j'aime", "je hais");
- with the reflexive pronoun of a pronominal verb ("tu te souviens");
- in the imperative, without a subject pronoun ("aime", "souviens-toi");
- in the subjunctive, without "que";
- with the preposition after it when the verb is given with one ("je pense à").
Use "il" for the third person singular and "ils" for the plural.''';

  @override
  String get transcriptionRule => 'pronouns and\nobligatory liaisons included';

  @override
  bool covers(GroupDetails details) => details.forms.isNotEmpty;

  @override
  List<Tense> build({
    required String lemma,
    required GroupDetails details,
    String? transcription,
    ConjugationTables fetched = const {},
  }) {
    final saved = details.forms['past_participle'];
    final participle = saved == null
        ? null
        : _participle(saved, _complement(lemma, transcription));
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
            if (cell.text.isNotEmpty) table.persons[index],
    };
    return [
      for (final table in _tables) ...[
        ?_tense(table, table.label, fetched[table.key] ?? const []),
        if (participle != null)
          for (final auxiliary in auxiliaries)
            ?_tense(
              table,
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

  Tense? _tense(_Table table, String name, List<WordForm> cells) =>
      cells.every((cell) => cell.text.isEmpty)
      ? null
      : Tense(
          tab: table.tab,
          group: table.label,
          name: name,
          persons: table.persons,
          cells: [
            for (final (index, cell) in cells.indexed)
              _withoutSubject(table.persons[index], cell),
          ],
        );

  WordForm _withoutSubject(String person, WordForm cell) =>
      cell.text.startsWith('$person ')
      ? WordForm(
          text: cell.text.substring(person.length + 1),
          transcription: cell.transcription,
        )
      : cell;

  List<WordForm> _compound(
    _Table table,
    String auxiliary,
    _Participle participle,
    Set<String> existingPersons, {
    required bool isPronominal,
  }) => [
    for (final (index, person) in table.persons.indexed)
      if (existingPersons.contains(person))
        _compoundCell(
          person,
          auxiliary,
          table.key,
          index,
          participle,
          isPronominal: isPronominal,
        )
      else
        absentForm,
  ];

  WordForm _compoundCell(
    String person,
    String auxiliary,
    String tense,
    int index,
    _Participle participle, {
    required bool isPronominal,
  }) {
    var phrase = _auxiliaryForm(auxiliary, tense, index);
    if (isPronominal) {
      phrase = _preceded(_reflexivePronouns[person]!, phrase);
    }
    phrase = _completed(phrase, participle, person, auxiliary);
    final spoken = _preceded(person, phrase);
    return WordForm(
      text: person == 'je' ? spoken.text : '$person ${phrase.text}',
      transcription: _slashed(spoken.transcription),
    );
  }

  List<WordForm> _compoundImperative(
    String auxiliary,
    _Participle participle,
    List<WordForm> simpleCells, {
    required bool isPronominal,
  }) => [
    if (!isPronominal)
      for (final (index, cell) in simpleCells.indexed)
        if (cell.text.isEmpty)
          absentForm
        else
          _spoken(
            _completed(
              _auxiliaryForm(auxiliary, _imperative, index),
              participle,
              _imperativePersons[index],
              auxiliary,
            ),
          ),
  ];

  WordForm? _complement(String lemma, String? transcription) {
    final words = lemma.split(' ');
    final beforeComplement = _pronounsBeforeInfinitive.contains(words.first)
        ? 2
        : 1;
    final rest = words.skip(beforeComplement).toList();
    if (rest.isEmpty) return null;
    final sounds = transcription == null
        ? const <String>[]
        : bareTranscription(transcription).split(' ');
    return WordForm(
      text: rest.join(' '),
      transcription: sounds.length > rest.length
          ? sounds.sublist(sounds.length - rest.length).join(' ')
          : null,
    );
  }

  _Participle _participle(WordForm saved, WordForm? complement) {
    var text = saved.text.split('/').first.trim();
    var sounds = switch (saved.transcription) {
      final transcription? => bareTranscription(transcription).split(' '),
      null => null,
    };
    if (complement != null && text.endsWith(' ${complement.text}')) {
      text = text.substring(0, text.length - complement.text.length - 1);
      final count = complement.text.split(' ').length;
      if (sounds != null && sounds.length > count) {
        sounds = sounds.sublist(0, sounds.length - count);
      }
    }
    return (
      form: WordForm(text: text, transcription: sounds?.join(' ')),
      complement: complement,
    );
  }

  WordForm _completed(
    WordForm auxiliary,
    _Participle participle,
    String person,
    String auxiliaryName,
  ) {
    final (:form, :complement) = participle;
    final phrase = _followed(
      auxiliary,
      _agreed(form.text, person, auxiliaryName),
      form.transcription,
    );
    return complement == null
        ? phrase
        : _followed(phrase, complement.text, complement.transcription);
  }

  WordForm _auxiliaryForm(String auxiliary, String tense, int index) =>
      WordForm(
        text: _auxiliaryForms[auxiliary]![tense]![index],
        transcription: _auxiliaryTranscriptions[auxiliary]![tense]![index],
      );

  WordForm _followed(WordForm first, String text, String? transcription) =>
      WordForm(
        text: '${first.text} $text',
        transcription: transcription == null || first.transcription == null
            ? null
            : '${first.transcription} $transcription',
      );

  WordForm _preceded(String pronoun, WordForm next) {
    final beforeVowel = _startsWithVowel.hasMatch(next.text);
    final isElided = beforeVowel && pronoun.endsWith('e');
    final spoken = _pronounTranscriptions[pronoun]!;
    final sound = switch (next.transcription) {
      null => null,
      final rest when isElided => '${spoken.replaceAll('ə', '')}$rest',
      final rest when beforeVowel && _liaisonPronouns.contains(pronoun) =>
        '$spoken.z‿$rest',
      final rest => '$spoken $rest',
    };
    return WordForm(
      text: isElided
          ? '${pronoun.substring(0, pronoun.length - 1)}\'${next.text}'
          : '$pronoun ${next.text}',
      transcription: sound,
    );
  }

  WordForm _spoken(WordForm form) =>
      WordForm(text: form.text, transcription: _slashed(form.transcription));

  String? _slashed(String? transcription) =>
      transcription == null ? null : '/$transcription/';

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
