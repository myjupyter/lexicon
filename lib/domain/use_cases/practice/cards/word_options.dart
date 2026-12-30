import 'dart:math';

import 'package:lexicon/utils/lookup_key.dart';
import 'package:lexicon/domain/models/part_of_speech.dart';
import 'package:lexicon/domain/models/word.dart';

const _maxOptions = 8;
const _minOptions = 4;

List<String>? wordOptions(
  List<Word> saved, {
  required String answer,
  required PartOfSpeech partOfSpeech,
  required String revealed,
  required Random random,
}) {
  final answerKey = lookupKey(answer);
  final prefix = lookupKey(revealed);
  final others = <String, ({String headword, int rank})>{};
  for (final word in saved.toList()..shuffle(random)) {
    final key = lookupKey(word.headword);
    if (key == answerKey) continue;
    final startsAlike = prefix.isNotEmpty && key.startsWith(prefix);
    final isSamePart = word.groups.any(
      (group) => group.partOfSpeech == partOfSpeech,
    );
    others[key] = (
      headword: word.headword,
      rank: (startsAlike ? 2 : 0) + (isSamePart ? 1 : 0),
    );
  }
  if (others.length + 1 < _minOptions) return null;
  final ranked = others.values.toList()
    ..sort((a, b) => b.rank.compareTo(a.rank));
  return [
    answer,
    for (final other in ranked.take(_maxOptions - 1)) other.headword,
  ]..shuffle(random);
}
