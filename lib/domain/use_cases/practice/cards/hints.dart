import 'dart:math';

import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/use_cases/practice/answer_check.dart';

const _maxHints = 3;
final _letter = RegExp(r'\p{L}', unicode: true);

int hintLimit(String answer) =>
    min(_maxHints, _letter.allMatches(answer).length ~/ 2);

String hintedPrefix(
  String answer, {
  required String typed,
  required Language language,
}) {
  final expected = normalizeApostrophes(answer);
  final input = withoutArticle(
    normalizeApostrophes(typed).trimLeft(),
    language,
  );
  var end = 0;
  while (end < expected.length &&
      end < input.length &&
      expected[end] == input[end]) {
    end++;
  }
  while (end < answer.length && !_letter.hasMatch(answer[end])) {
    end++;
  }
  return answer.substring(0, min(end + 1, answer.length));
}
