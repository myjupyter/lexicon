import 'package:flutter/foundation.dart';

import 'package:lexicon/domain/models/word_group.dart';

@immutable
class WordVariant {
  const WordVariant({
    required this.lemma,
    required this.hint,
    required this.groups,
    this.usedInText = false,
  });

  factory WordVariant.fromJson(Map<String, dynamic> json) => WordVariant(
    lemma: json['lemma'] as String,
    hint: json['hint'] as String,
    groups: [
      for (final group in json['groups'] as List)
        WordGroup.fromJson(group as Map<String, dynamic>),
    ],
    usedInText: json['usedInText'] as bool? ?? false,
  );

  final String lemma;
  final String hint;
  final List<WordGroup> groups;
  final bool usedInText;

  List<WordGroup> get hintedGroups => [
    for (final group in groups) group.withHint(hint),
  ];

  Map<String, dynamic> toJson() => {
    'lemma': lemma,
    'hint': hint,
    'groups': [for (final group in groups) group.toJson()],
    if (usedInText) 'usedInText': true,
  };

  @override
  bool operator ==(Object other) =>
      other is WordVariant &&
      other.lemma == lemma &&
      other.hint == hint &&
      listEquals(other.groups, groups) &&
      other.usedInText == usedInText;

  @override
  int get hashCode =>
      Object.hash(lemma, hint, Object.hashAll(groups), usedInText);
}
