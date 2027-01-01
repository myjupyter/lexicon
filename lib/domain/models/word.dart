import 'package:flutter/foundation.dart';

import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/pipeline.dart';
import 'package:lexicon/domain/models/word_group.dart';
import 'package:lexicon/domain/models/word_variant.dart';

const wordSubjectType = 'word';
const enrichPipeline = 'enrich';
const conjugatePipeline = 'conjugate';

@immutable
class Word {
  const Word({
    required this.id,
    required this.enteredWord,
    required this.studiedLanguage,
    required this.nativeLanguage,
    required this.modelId,
    required this.createdAt,
    this.filledBy,
    this.lemma,
    this.groups = const [],
    this.variants = const [],
  });

  final String id;
  final String enteredWord;
  final String? lemma;
  final Language studiedLanguage;
  final Language nativeLanguage;
  final List<WordGroup> groups;
  final List<WordVariant> variants;
  final String modelId;
  final String? filledBy;
  final DateTime createdAt;

  String get headword => lemma ?? enteredWord;

  Iterable<String> get translations => [
    for (final group in groups)
      for (final sense in group.senses ?? const <WordSense>[])
        ...sense.translations,
  ];

  Iterable<WordSense> get _markedSenses => [
    for (final group in groups)
      for (final sense in group.senses ?? const <WordSense>[])
        if (sense.isLearning) sense,
  ];

  int? get score {
    final scores = [
      for (final sense in _markedSenses) sense.progress?.score ?? 0,
    ];
    if (scores.isEmpty) return null;
    return scores.reduce((total, score) => total + score) ~/ scores.length;
  }

  bool get isLearned =>
      _markedSenses.isNotEmpty &&
      _markedSenses.every((sense) => sense.progress?.isLearned ?? false);

  WordGroup? groupById(String id) =>
      groups.where((group) => group.id == id).firstOrNull;

  Word withGroup(String id, WordGroup Function(WordGroup group) change) =>
      copyWith(
        groups: [
          for (final group in groups) group.id == id ? change(group) : group,
        ],
      );

  bool get wasEnteredDifferently =>
      enteredWord.toLowerCase() != headword.toLowerCase();

  Word copyWith({
    String? enteredWord,
    String? lemma,
    List<WordGroup>? groups,
    List<WordVariant>? variants,
    String? modelId,
    String? filledBy,
  }) => Word(
    id: id,
    enteredWord: enteredWord ?? this.enteredWord,
    lemma: lemma ?? this.lemma,
    studiedLanguage: studiedLanguage,
    nativeLanguage: nativeLanguage,
    groups: groups ?? this.groups,
    variants: variants ?? this.variants,
    modelId: modelId ?? this.modelId,
    filledBy: filledBy ?? this.filledBy,
    createdAt: createdAt,
  );

  @override
  bool operator ==(Object other) =>
      other is Word &&
      other.id == id &&
      other.enteredWord == enteredWord &&
      other.lemma == lemma &&
      other.studiedLanguage == studiedLanguage &&
      other.nativeLanguage == nativeLanguage &&
      listEquals(other.groups, groups) &&
      listEquals(other.variants, variants) &&
      other.modelId == modelId &&
      other.filledBy == filledBy &&
      other.createdAt == createdAt;

  @override
  int get hashCode => Object.hash(
    id,
    enteredWord,
    lemma,
    studiedLanguage,
    nativeLanguage,
    Object.hashAll(groups),
    Object.hashAll(variants),
    modelId,
    filledBy,
    createdAt,
  );
}

@immutable
class SavedWord {
  const SavedWord({required this.word, this.run});

  final Word word;
  final PipelineRun? run;

  bool get isFinished => run == null || run!.status == PipelineStatus.done;

  bool get canBeRefilled =>
      word.lemma != null &&
      word.groups.isNotEmpty &&
      run?.status != PipelineStatus.pending &&
      run?.status != PipelineStatus.running;

  @override
  bool operator ==(Object other) =>
      other is SavedWord && other.word == word && other.run == run;

  @override
  int get hashCode => Object.hash(word, run);
}
