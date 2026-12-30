import 'package:lexicon/domain/models/conjugation.dart';
import 'package:lexicon/domain/models/word_group.dart';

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

const _transcriptions = {
  'I': 'aɪ',
  'you': 'ju',
  'she': 'ʃi',
  'we': 'wi',
  'they': 'ðeɪ',
  'am': 'æm',
  'are': 'ɑr',
  'is': 'ɪz',
  'was': 'wʌz',
  'were': 'wɜr',
  'have': 'hæv',
  'has': 'hæz',
  'had': 'hæd',
  'been': 'bɪn',
  'be': 'bi',
  'will': 'wɪl',
  'would': 'wʊd',
};

WordForm _word(String text) =>
    WordForm(text: text, transcription: _transcriptions[text]);

WordForm _phrase(List<WordForm> words) {
  final sounds = [
    for (final word in words)
      if (word.transcription case final transcription?)
        bareTranscription(transcription),
  ];
  return WordForm(
    text: words.map((word) => word.text).join(' '),
    transcription: sounds.length == words.length
        ? '/${sounds.join(' ')}/'
        : null,
  );
}

class EnglishConjugation extends ConjugationBuilder {
  const EnglishConjugation();

  @override
  List<TableSpec> get requestedTables => const [];

  @override
  String get formRules => '';

  @override
  String get transcriptionRule => '';

  @override
  bool covers(GroupDetails details) =>
      details.attributes['type'] != 'modal' &&
      _requiredForms.every(details.forms.containsKey);

  @override
  List<Tense> build({
    required String lemma,
    required GroupDetails details,
    String? transcription,
    ConjugationTables fetched = const {},
  }) {
    if (!covers(details)) return const [];
    WordForm form(String key) => details.forms[key]!;
    final base = WordForm(text: lemma, transcription: transcription);
    final ing = form('ing');
    final participle = form('past_participle');
    final been = _word('been');
    List<WordForm> every(WordForm verb) => [for (final _ in _persons) verb];
    List<WordForm> words(List<String> verbs) => verbs.map(_word).toList();
    final be = words(_be['present']!);
    final was = words(_be['past']!);
    final have = words(_have['present']!);
    final had = words(_have['past']!);
    final isBe = lemma == 'be' || lemma.startsWith('be ');
    final particle = isBe ? _afterBe(lemma, transcription) : null;
    List<WordForm> withParticle(List<WordForm> verbs) => [
      for (final verb in verbs)
        particle == null ? verb : _phrase([verb, particle]),
    ];
    final present = isBe
        ? withParticle(be)
        : [
            for (final person in _persons)
              person == 'she' ? form('third_person') : base,
          ];
    final past = isBe ? withParticle(was) : every(form('past'));

    List<Tense> tenses(
      String tab,
      String group,
      List<(String, List<WordForm>, List<WordForm>)> columns,
    ) => [
      for (final (name, verbs, rest) in columns)
        Tense(
          tab: tab,
          group: group,
          name: name,
          persons: _persons,
          cells: [
            for (final (index, person) in _persons.indexed)
              _withPronoun(person, [verbs[index], ...rest]),
          ],
        ),
    ];
    List<Tense> modal(String tab, String auxiliary) {
      final verbs = every(_word(auxiliary));
      return [
        ...tenses(tab, 'Simple · Continuous', [
          ('Simple', verbs, [base]),
          ('Continuous', verbs, [_word('be'), ing]),
        ]),
        ...tenses(tab, 'Perfect · Continuous', [
          ('Perfect', verbs, [_word('have'), participle]),
          ('Perfect continuous', verbs, [_word('have'), been, ing]),
        ]),
      ];
    }

    return [
      ...tenses('Present', 'Simple · Continuous', [
        ('Simple', present, []),
        ('Continuous', be, [ing]),
      ]),
      ...tenses('Present', 'Perfect · Continuous', [
        ('Perfect', have, [participle]),
        ('Perfect continuous', have, [been, ing]),
      ]),
      ...tenses('Past', 'Simple · Continuous', [
        ('Simple', past, []),
        ('Continuous', was, [ing]),
      ]),
      ...tenses('Past', 'Perfect · Continuous', [
        ('Perfect', had, [participle]),
        ('Perfect continuous', had, [been, ing]),
      ]),
      ...modal('Future', 'will'),
      ...modal('Conditional', 'would'),
    ];
  }

  WordForm? _afterBe(String lemma, String? transcription) {
    if (lemma == 'be') return null;
    final sounds = transcription == null
        ? const <String>[]
        : bareTranscription(transcription).split(' ').skip(1).toList();
    return WordForm(
      text: lemma.substring('be '.length),
      transcription: sounds.isEmpty ? null : sounds.join(' '),
    );
  }

  WordForm _withPronoun(String person, List<WordForm> words) => WordForm(
    text: _phrase(words).text,
    transcription: _phrase([_word(person), ...words]).transcription,
  );
}
