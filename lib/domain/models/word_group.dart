import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import 'package:lexicon/domain/models/gender.dart';
import 'package:lexicon/domain/models/part_of_speech.dart';
import 'package:lexicon/domain/models/practice.dart';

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
    this.id = '',
    required this.meaning,
    required this.grammar,
    required this.examples,
    this.translations = const [],
    this.isLearning = false,
    this.progress,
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

  final String id;
  final List<String> translations;
  final String meaning;
  final String grammar;
  final List<Example> examples;
  final bool isLearning;
  final SenseProgress? progress;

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
      listEquals(other.examples, examples) &&
      other.isLearning == isLearning &&
      other.progress == progress;

  @override
  int get hashCode => Object.hash(
    Object.hashAll(translations),
    meaning,
    grammar,
    Object.hashAll(examples),
    isLearning,
    progress,
  );
}

@immutable
class WordForm {
  const WordForm({
    required this.text,
    this.transcription,
    this.examples = const [],
  });

  factory WordForm.fromJson(Object? json) => switch (json) {
    final String text => WordForm(text: text),
    _ => WordForm._fromMap(json as Map<String, dynamic>),
  };

  factory WordForm._fromMap(Map<String, dynamic> json) => WordForm(
    text: json['text'] as String,
    transcription: json['transcription'] as String?,
    examples: [
      for (final example in json['examples'] as List? ?? const [])
        Example.fromJson(example as Map<String, dynamic>),
    ],
  );

  final String text;
  final String? transcription;
  final List<Example> examples;

  Map<String, dynamic> toJson() => {
    'text': text,
    'transcription': ?transcription,
    if (examples.isNotEmpty)
      'examples': [for (final example in examples) example.toJson()],
  };

  @override
  bool operator ==(Object other) =>
      other is WordForm &&
      other.text == text &&
      other.transcription == transcription &&
      listEquals(other.examples, examples);

  @override
  int get hashCode =>
      Object.hash(text, transcription, Object.hashAll(examples));
}

@immutable
class GroupDetails {
  const GroupDetails({this.attributes = const {}, this.forms = const {}});

  factory GroupDetails.fromJson(Map<String, dynamic> json) => GroupDetails(
    attributes: (json['attributes'] as Map).cast<String, String>(),
    forms: {
      for (final MapEntry(:key, :value) in (json['forms'] as Map).entries)
        key as String: WordForm.fromJson(value),
    },
  );

  final Map<String, String> attributes;
  final Map<String, WordForm> forms;

  Map<String, dynamic> toJson() => {
    'attributes': attributes,
    'forms': {
      for (final MapEntry(:key, :value) in forms.entries) key: value.toJson(),
    },
  };

  @override
  bool operator ==(Object other) =>
      other is GroupDetails &&
      mapEquals(other.attributes, attributes) &&
      mapEquals(other.forms, forms);

  @override
  int get hashCode => Object.hash(_hashOf(attributes), _hashOf(forms));

  static int _hashOf(Map<String, Object> map) => Object.hashAllUnordered(
    map.entries.map((entry) => Object.hash(entry.key, entry.value)),
  );
}

@immutable
class WordGroup {
  const WordGroup({
    this.id = '',
    required this.partOfSpeech,
    required this.transcription,
    this.gender,
    this.hint,
    this.senses,
    this.details,
    this.expectsDetails = false,
    this.conjugation,
  });

  factory WordGroup.fromJson(Map<String, dynamic> json) => WordGroup(
    id: json['id'] as String? ?? '',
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
    details: switch (json['details'] as Map<String, dynamic>?) {
      final details? => GroupDetails.fromJson(details),
      null => null,
    },
    expectsDetails: json['expectsDetails'] as bool? ?? false,
    conjugation: (json['conjugation'] as Map<String, dynamic>?)?.map(
      (tense, cells) =>
          MapEntry(tense, (cells as List).map(WordForm.fromJson).toList()),
    ),
  );

  final String id;
  final PartOfSpeech partOfSpeech;
  final String transcription;
  final Gender? gender;
  final String? hint;
  final List<WordSense>? senses;
  final GroupDetails? details;
  final bool expectsDetails;
  final Map<String, List<WordForm>>? conjugation;

  WordGroup withoutContent() => WordGroup(
    id: id,
    partOfSpeech: partOfSpeech,
    transcription: transcription,
    gender: gender,
    hint: hint,
  );

  WordGroup withContentOf(WordGroup other) =>
      _copyWith(id: other.id, senses: other.senses, details: other.details);

  WordGroup withId(String id) => _copyWith(id: id);

  WordGroup withSenses(List<WordSense> senses) => _copyWith(senses: senses);

  WordGroup withHint(String hint) => _copyWith(hint: hint);

  WordGroup withDetails(GroupDetails details) => _copyWith(details: details);

  WordGroup withConjugation(Map<String, List<WordForm>> conjugation) =>
      _copyWith(conjugation: conjugation);

  WordGroup awaitingDetails() => _copyWith(expectsDetails: true);

  WordGroup _copyWith({
    String? id,
    String? hint,
    List<WordSense>? senses,
    GroupDetails? details,
    bool? expectsDetails,
    Map<String, List<WordForm>>? conjugation,
  }) => WordGroup(
    id: id ?? this.id,
    partOfSpeech: partOfSpeech,
    transcription: transcription,
    gender: gender,
    hint: hint ?? this.hint,
    senses: senses ?? this.senses,
    details: details ?? this.details,
    expectsDetails: expectsDetails ?? this.expectsDetails,
    conjugation: conjugation ?? this.conjugation,
  );

  Map<String, dynamic> toJson() => {
    if (id.isNotEmpty) 'id': id,
    'partOfSpeech': partOfSpeech.code,
    'transcription': transcription,
    'gender': ?gender?.code,
    'hint': ?hint,
    'senses': ?senses?.map((sense) => sense.toJson()).toList(),
    'details': ?details?.toJson(),
    if (expectsDetails) 'expectsDetails': true,
    'conjugation': ?conjugation?.map(
      (tense, cells) =>
          MapEntry(tense, [for (final cell in cells) cell.toJson()]),
    ),
  };

  @override
  bool operator ==(Object other) =>
      other is WordGroup &&
      other.partOfSpeech == partOfSpeech &&
      other.transcription == transcription &&
      other.gender == gender &&
      other.hint == hint &&
      listEquals(other.senses, senses) &&
      other.details == details &&
      other.expectsDetails == expectsDetails &&
      _sameTables(other.conjugation, conjugation);

  @override
  int get hashCode => Object.hash(
    partOfSpeech,
    transcription,
    gender,
    hint,
    senses == null ? null : Object.hashAll(senses!),
    details,
    expectsDetails,
    conjugation == null
        ? null
        : Object.hashAllUnordered(
            conjugation!.entries.map(
              (table) => Object.hash(table.key, Object.hashAll(table.value)),
            ),
          ),
  );

  static bool _sameTables(
    Map<String, List<WordForm>>? first,
    Map<String, List<WordForm>>? second,
  ) {
    if (first == null || second == null) return first == second;
    return first.length == second.length &&
        first.keys.every((key) => listEquals(first[key], second[key]));
  }
}

List<WordGroup> withGroupIds(List<WordGroup> groups) => [
  for (final group in groups)
    group.id.isEmpty ? group.withId(const Uuid().v4()) : group,
];
