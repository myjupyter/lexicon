import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/use_cases/word_prompt.dart';

void main() {
  test('a different native language asks for translations', () {
    const prompt = WordPrompt(studied: Language.en, native: Language.ru);

    expect(prompt.systemInstruction, contains('Russian-speaking person'));
    expect(prompt.systemInstruction, contains('"translations": 1 to 3'));
    expect(prompt.systemInstruction, isNot(contains('Do not include')));
    expect(
      jsonEncode(prompt.responseSchema.toMap()),
      allOf(contains('"translations"'), contains('"translation"')),
    );
  });

  test('the same native language leaves translations out', () {
    const prompt = WordPrompt(studied: Language.en, native: Language.en);

    expect(prompt.systemInstruction, isNot(contains('"translations": 1 to 3')));
    expect(
      prompt.systemInstruction,
      contains('Do not include "translations" or example translations.'),
    );
    expect(
      jsonEncode(prompt.responseSchema.toMap()),
      isNot(contains('translation')),
    );
  });
}
