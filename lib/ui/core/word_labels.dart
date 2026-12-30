import 'package:lexicon/domain/models/gender.dart';
import 'package:lexicon/domain/models/part_of_speech.dart';

extension PartOfSpeechLabels on PartOfSpeech {
  String get label => switch (this) {
    PartOfSpeech.noun => 'Noun',
    PartOfSpeech.verb => 'Verb',
    PartOfSpeech.adjective => 'Adjective',
    PartOfSpeech.adverb => 'Adverb',
    PartOfSpeech.pronoun => 'Pronoun',
    PartOfSpeech.preposition => 'Preposition',
    PartOfSpeech.conjunction => 'Conjunction',
    PartOfSpeech.interjection => 'Interjection',
    PartOfSpeech.determiner => 'Determiner',
    PartOfSpeech.phrasalVerb => 'Phrasal verb',
    PartOfSpeech.idiom => 'Idiom',
    PartOfSpeech.phrase => 'Phrase',
  };
}

extension GenderLabels on Gender {
  String get label => switch (this) {
    Gender.masculine => 'masculine',
    Gender.feminine => 'feminine',
    Gender.masculineOrFeminine => 'masculine or feminine',
  };
}
