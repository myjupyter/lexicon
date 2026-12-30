import 'package:flutter/foundation.dart';

import 'package:lexicon/domain/models/source_context.dart';

final _word = RegExp(
  r"[\p{L}\p{M}\p{N}]+(?:['’\-‐‑][\p{L}\p{M}\p{N}]+)*",
  unicode: true,
);

@immutable
class TextToken {
  const TextToken(this.text, this.span);

  final String text;
  final WordSpan span;

  @override
  bool operator ==(Object other) =>
      other is TextToken && other.text == text && other.span == span;

  @override
  int get hashCode => Object.hash(text, span);

  @override
  String toString() => 'TextToken($text, $span)';
}

@immutable
class SelectedExpression {
  const SelectedExpression({required this.text, required this.spans});

  factory SelectedExpression.of(Iterable<TextToken> tokens) {
    final ordered = tokens.toList()
      ..sort((a, b) => a.span.start.compareTo(b.span.start));
    return SelectedExpression(
      text: ordered.map((token) => token.text).join(' '),
      spans: [for (final token in ordered) token.span],
    );
  }

  final String text;
  final List<WordSpan> spans;

  @override
  bool operator ==(Object other) =>
      other is SelectedExpression &&
      other.text == text &&
      listEquals(other.spans, spans);

  @override
  int get hashCode => Object.hash(text, Object.hashAll(spans));
}

List<TextToken> tokenize(String text) => [
  for (final match in _word.allMatches(text))
    TextToken(match[0]!, WordSpan(match.start, match.end)),
];
