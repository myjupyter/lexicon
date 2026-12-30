import 'package:flutter/foundation.dart';

import 'package:lexicon/domain/models/language.dart';

const contextSubjectType = 'context';
const translatePipeline = 'translate';

@immutable
class WordSpan {
  const WordSpan(this.start, this.end);

  factory WordSpan.fromJson(List<dynamic> json) =>
      WordSpan(json[0] as int, json[1] as int);

  final int start;
  final int end;

  List<int> toJson() => [start, end];

  @override
  bool operator ==(Object other) =>
      other is WordSpan && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'WordSpan($start, $end)';
}

List<WordSpan> mergeSpans(Iterable<WordSpan> spans) =>
    spans.toSet().toList()..sort((a, b) => a.start.compareTo(b.start));

@immutable
class SourceContext {
  const SourceContext({
    required this.id,
    required this.studiedLanguage,
    required this.nativeLanguage,
    required this.text,
    required this.createdAt,
    this.translation,
  });

  final String id;
  final Language studiedLanguage;
  final Language nativeLanguage;
  final String text;
  final String? translation;
  final DateTime createdAt;

  bool get awaitsTranslation =>
      translation == null && studiedLanguage != nativeLanguage;

  Object get _fields =>
      (id, studiedLanguage, nativeLanguage, text, translation, createdAt);

  @override
  bool operator ==(Object other) =>
      other is SourceContext && other._fields == _fields;

  @override
  int get hashCode => _fields.hashCode;
}

@immutable
class ContextLink {
  const ContextLink({
    required this.id,
    required this.wordId,
    required this.contextId,
    required this.spans,
    this.groupIndex,
    this.senseIndex,
    this.matched = false,
  });

  final String id;
  final String wordId;
  final String contextId;
  final List<WordSpan> spans;
  final int? groupIndex;
  final int? senseIndex;
  final bool matched;

  @override
  bool operator ==(Object other) =>
      other is ContextLink &&
      other.id == id &&
      other.wordId == wordId &&
      other.contextId == contextId &&
      listEquals(other.spans, spans) &&
      other.groupIndex == groupIndex &&
      other.senseIndex == senseIndex &&
      other.matched == matched;

  @override
  int get hashCode => Object.hash(
    id,
    wordId,
    contextId,
    Object.hashAll(spans),
    groupIndex,
    senseIndex,
    matched,
  );
}

@immutable
class WordContext {
  const WordContext({required this.context, required this.link});

  final SourceContext context;
  final ContextLink link;

  @override
  bool operator ==(Object other) =>
      other is WordContext && other.context == context && other.link == link;

  @override
  int get hashCode => Object.hash(context, link);
}
