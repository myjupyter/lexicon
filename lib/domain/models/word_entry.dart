import 'package:flutter/foundation.dart';

import 'language.dart';
import 'part_of_speech.dart';

@immutable
class Example {
  const Example({required this.sentence, this.translation});

  factory Example.fromJson(Map<String, dynamic> json) => Example(
    sentence: json['sentence'] as String,
    translation: json['translation'] as String?,
  );

  final String sentence;
  final String? translation;

  Map<String, dynamic> toJson() => {
    'sentence': sentence,
    'translation': ?translation,
  };

  @override
  bool operator ==(Object other) =>
      other is Example &&
      other.sentence == sentence &&
      other.translation == translation;

  @override
  int get hashCode => Object.hash(sentence, translation);
}

@immutable
class Sense {
  const Sense({
    required this.partOfSpeech,
    required this.meaning,
    required this.grammar,
    required this.examples,
    this.translations = const [],
  });

  factory Sense.fromJson(Map<String, dynamic> json) => Sense(
    partOfSpeech: PartOfSpeech.fromCode(json['partOfSpeech'] as String),
    translations: [...?(json['translations'] as List?)?.cast<String>()],
    meaning: json['meaning'] as String,
    grammar: json['grammar'] as String,
    examples: [
      for (final example in json['examples'] as List)
        Example.fromJson(example as Map<String, dynamic>),
    ],
  );

  final PartOfSpeech partOfSpeech;
  final List<String> translations;
  final String meaning;
  final String grammar;
  final List<Example> examples;

  Map<String, dynamic> toJson() => {
    'partOfSpeech': partOfSpeech.code,
    if (translations.isNotEmpty) 'translations': translations,
    'meaning': meaning,
    'grammar': grammar,
    'examples': [for (final example in examples) example.toJson()],
  };

  @override
  bool operator ==(Object other) =>
      other is Sense &&
      other.partOfSpeech == partOfSpeech &&
      listEquals(other.translations, translations) &&
      other.meaning == meaning &&
      other.grammar == grammar &&
      listEquals(other.examples, examples);

  @override
  int get hashCode => Object.hash(
    partOfSpeech,
    Object.hashAll(translations),
    meaning,
    grammar,
    Object.hashAll(examples),
  );
}

@immutable
class WordEntry {
  const WordEntry({
    required this.id,
    required this.enteredWord,
    required this.lemma,
    required this.transcription,
    required this.studiedLanguage,
    required this.nativeLanguage,
    required this.senses,
    required this.modelId,
    required this.createdAt,
  });

  factory WordEntry.fromJson(Map<String, dynamic> json) => WordEntry(
    id: json['id'] as String,
    enteredWord: json['enteredWord'] as String,
    lemma: json['lemma'] as String,
    transcription: json['transcription'] as String,
    studiedLanguage: Language.fromCode(json['studiedLanguage'] as String),
    nativeLanguage: Language.fromCode(json['nativeLanguage'] as String),
    senses: [
      for (final sense in json['senses'] as List)
        Sense.fromJson(sense as Map<String, dynamic>),
    ],
    modelId: json['modelId'] as String,
    createdAt: DateTime.fromMillisecondsSinceEpoch(json['createdAt'] as int),
  );

  final String id;
  final String enteredWord;
  final String lemma;
  final String transcription;
  final Language studiedLanguage;
  final Language nativeLanguage;
  final List<Sense> senses;
  final String modelId;
  final DateTime createdAt;

  bool get wasEnteredDifferently =>
      enteredWord.toLowerCase() != lemma.toLowerCase();

  Map<String, dynamic> toJson() => {
    'id': id,
    'enteredWord': enteredWord,
    'lemma': lemma,
    'transcription': transcription,
    'studiedLanguage': studiedLanguage.code,
    'nativeLanguage': nativeLanguage.code,
    'senses': [for (final sense in senses) sense.toJson()],
    'modelId': modelId,
    'createdAt': createdAt.millisecondsSinceEpoch,
  };

  @override
  bool operator ==(Object other) =>
      other is WordEntry &&
      other.id == id &&
      other.enteredWord == enteredWord &&
      other.lemma == lemma &&
      other.transcription == transcription &&
      other.studiedLanguage == studiedLanguage &&
      other.nativeLanguage == nativeLanguage &&
      listEquals(other.senses, senses) &&
      other.modelId == modelId &&
      other.createdAt == createdAt;

  @override
  int get hashCode => Object.hash(
    id,
    enteredWord,
    lemma,
    transcription,
    studiedLanguage,
    nativeLanguage,
    Object.hashAll(senses),
    modelId,
    createdAt,
  );
}
