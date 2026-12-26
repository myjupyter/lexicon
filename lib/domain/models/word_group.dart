import 'package:flutter/foundation.dart';

import 'gender.dart';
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
class WordSense {
  const WordSense({
    required this.meaning,
    required this.grammar,
    required this.examples,
    this.translations = const [],
  });

  factory WordSense.fromJson(Map<String, dynamic> json) => WordSense(
    translations: [...?(json['translations'] as List?)?.cast<String>()],
    meaning: json['meaning'] as String,
    grammar: json['grammar'] as String,
    examples: [
      for (final example in json['examples'] as List)
        Example.fromJson(example as Map<String, dynamic>),
    ],
  );

  final List<String> translations;
  final String meaning;
  final String grammar;
  final List<Example> examples;

  Map<String, dynamic> toJson() => {
    if (translations.isNotEmpty) 'translations': translations,
    'meaning': meaning,
    'grammar': grammar,
    'examples': [for (final example in examples) example.toJson()],
  };

  @override
  bool operator ==(Object other) =>
      other is WordSense &&
      listEquals(other.translations, translations) &&
      other.meaning == meaning &&
      other.grammar == grammar &&
      listEquals(other.examples, examples);

  @override
  int get hashCode => Object.hash(
    Object.hashAll(translations),
    meaning,
    grammar,
    Object.hashAll(examples),
  );
}

@immutable
class WordGroup {
  const WordGroup({
    required this.partOfSpeech,
    required this.transcription,
    this.gender,
    this.hint,
    this.senses,
  });

  factory WordGroup.fromJson(Map<String, dynamic> json) => WordGroup(
    partOfSpeech: PartOfSpeech.fromCode(json['partOfSpeech'] as String),
    transcription: json['transcription'] as String,
    gender: switch (json['gender'] as String?) {
      final code? => Gender.fromCode(code),
      null => null,
    },
    hint: json['hint'] as String?,
    senses: (json['senses'] as List?)
        ?.map((sense) => WordSense.fromJson(sense as Map<String, dynamic>))
        .toList(),
  );

  final PartOfSpeech partOfSpeech;
  final String transcription;
  final Gender? gender;
  final String? hint;
  final List<WordSense>? senses;

  WordGroup withSenses(List<WordSense> senses) => WordGroup(
    partOfSpeech: partOfSpeech,
    transcription: transcription,
    gender: gender,
    hint: hint,
    senses: senses,
  );

  WordGroup withHint(String hint) => WordGroup(
    partOfSpeech: partOfSpeech,
    transcription: transcription,
    gender: gender,
    hint: hint,
    senses: senses,
  );

  Map<String, dynamic> toJson() => {
    'partOfSpeech': partOfSpeech.code,
    'transcription': transcription,
    'gender': ?gender?.code,
    'hint': ?hint,
    'senses': ?senses?.map((sense) => sense.toJson()).toList(),
  };

  @override
  bool operator ==(Object other) =>
      other is WordGroup &&
      other.partOfSpeech == partOfSpeech &&
      other.transcription == transcription &&
      other.gender == gender &&
      other.hint == hint &&
      listEquals(other.senses, senses);

  @override
  int get hashCode => Object.hash(
    partOfSpeech,
    transcription,
    gender,
    hint,
    senses == null ? null : Object.hashAll(senses!),
  );
}
