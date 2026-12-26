import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/part_of_speech.dart';
import 'package:lexicon/domain/models/word.dart';
import 'package:lexicon/domain/models/word_group.dart';
import 'package:lexicon/domain/use_cases/practice/cards/hints.dart';
import 'package:lexicon/domain/use_cases/practice/cards/word_options.dart';

import '../../../../../testing/sample_words.dart';

void main() {
  String hint(String answer, String typed, [Language language = Language.en]) =>
      hintedPrefix(answer, typed: typed, language: language);

  test('offers hints for at most half of the letters, up to three', () {
    expect(hintLimit('a'), 0);
    expect(hintLimit('run'), 1);
    expect(hintLimit('walk'), 2);
    expect(hintLimit('receive'), 3);
    expect(hintLimit("l'or"), 1);
  });

  test('reveals the first letter not yet typed correctly', () {
    expect(hint('receive', ''), 'r');
    expect(hint('receive', 'REC'), 'rece');
    expect(hint('receive', 'rex'), 'rec');
    expect(hint('give up', 'give'), 'give u');
    expect(hint('école', "l'é", Language.fr), 'éc');
  });

  List<String>? options(List<Word> saved, {String revealed = ''}) =>
      wordOptions(
        saved,
        answer: 'word0',
        partOfSpeech: PartOfSpeech.verb,
        revealed: revealed,
        random: Random(1),
      );

  Word saved(String headword, {PartOfSpeech part = PartOfSpeech.noun}) {
    final word = numberedWord(headword.hashCode);
    return word.copyWith(
      lemma: headword,
      groups: [WordGroup(partOfSpeech: part, transcription: '')],
    );
  }

  test('offers no choice with fewer than four words', () {
    expect(options([for (var i = 0; i < 3; i++) numberedWord(i)]), isNull);
    expect(
      options([for (var i = 0; i < 4; i++) numberedWord(i)]),
      hasLength(4),
    );
  });

  test('offers eight words containing the answer', () {
    final chosen = options([for (var i = 0; i < 20; i++) numberedWord(i)])!;

    expect(chosen, hasLength(8));
    expect(chosen.toSet(), hasLength(8));
    expect(chosen, contains('word0'));
  });

  test('prefers revealed first letters, then the part of speech', () {
    final chosen = options([
      for (var i = 0; i < 10; i++) saved('noun$i'),
      for (var i = 0; i < 5; i++) saved('verb$i', part: PartOfSpeech.verb),
      saved('wo-one'),
      saved('wo-two'),
    ], revealed: 'wo')!;

    expect(chosen, containsAll(['word0', 'wo-one', 'wo-two']));
    expect(chosen.where((word) => word.startsWith('verb')), hasLength(5));
  });
}
