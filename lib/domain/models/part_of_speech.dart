enum PartOfSpeech {
  noun('noun'),
  verb('verb'),
  adjective('adjective'),
  adverb('adverb'),
  pronoun('pronoun'),
  preposition('preposition'),
  conjunction('conjunction'),
  interjection('interjection'),
  determiner('determiner'),
  phrasalVerb('phrasal_verb'),
  idiom('idiom'),
  phrase('phrase');

  const PartOfSpeech(this.code);

  final String code;

  static PartOfSpeech fromCode(String code) => values.firstWhere(
    (value) => value.code == code,
    orElse: () => throw FormatException('Unknown part of speech', code),
  );
}
