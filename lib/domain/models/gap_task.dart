import 'package:flutter/foundation.dart';

const sentenceGap = '___';

typedef AskedWord = ({String wordId, String senseId});

@immutable
class GapTask {
  const GapTask({
    required this.wordId,
    required this.senseId,
    required this.sentence,
    required this.answer,
    required this.distractors,
    this.translation,
  });

  factory GapTask.fromJson(Map<String, dynamic> json) => GapTask(
    wordId: json['wordId'] as String,
    senseId: json['senseId'] as String,
    sentence: json['sentence'] as String,
    answer: json['answer'] as String,
    distractors: (json['distractors'] as List).cast<String>(),
    translation: json['translation'] as String?,
  );

  final String wordId;
  final String senseId;
  final String sentence;
  final String answer;
  final List<String> distractors;
  final String? translation;

  String get completed => sentence.replaceFirst(sentenceGap, answer);

  Map<String, dynamic> toJson() => {
    'wordId': wordId,
    'senseId': senseId,
    'sentence': sentence,
    'answer': answer,
    'distractors': distractors,
    'translation': ?translation,
  };

  @override
  bool operator ==(Object other) =>
      other is GapTask &&
      other.wordId == wordId &&
      other.senseId == senseId &&
      other.sentence == sentence &&
      other.answer == answer &&
      listEquals(other.distractors, distractors) &&
      other.translation == translation;

  @override
  int get hashCode => Object.hash(
    wordId,
    senseId,
    sentence,
    answer,
    Object.hashAll(distractors),
    translation,
  );
}
