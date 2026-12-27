import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/language_level.dart';
import 'package:lexicon/domain/models/source_context.dart';
import 'package:lexicon/domain/use_cases/practice/gaps/gap_prompt.dart';
import 'package:lexicon/domain/use_cases/practice/sense_selection.dart';

import '../../../../../testing/sample_words.dart';

void main() {
  test('asks for level B1 when none is set', () {
    const prompt = GapPrompt(studied: Language.en);

    expect(prompt.systemInstruction, contains('level B1'));
  });

  test('asks for the level of the user', () {
    const prompt = GapPrompt(studied: Language.en, level: LanguageLevel.a2);

    expect(prompt.systemInstruction, contains('level A2'));
  });

  test('sends the marked sense', () {
    final word = twoSenseRun().word;
    const link = ContextLink(
      id: 'link',
      wordId: 'run-id',
      contextId: 'context',
      spans: [],
      groupIndex: 0,
      senseIndex: 1,
    );

    final message = const GapPrompt(studied: Language.en).userMessage([
      (word: word, used: usedSense(word, [link])!),
    ]);

    expect(jsonDecode(message), [
      {
        'id': '1',
        'word': 'run',
        'partOfSpeech': 'verb',
        'meaning': manageSense.meaning,
        'translateInto': 'Russian',
      },
    ]);
  });

  test('asks for no translation in the studied language', () {
    final word = englishReceive().word;

    final message = const GapPrompt(studied: Language.en)
        .userMessage([(word: word, used: usedSense(word, const [])!)]);

    expect(message, isNot(contains('translateInto')));
  });
}
