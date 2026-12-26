import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/domain/models/gender.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/part_of_speech.dart';
import 'package:lexicon/domain/models/word_group.dart';
import 'package:lexicon/domain/use_cases/enrichment/classify_prompt.dart';
import 'package:lexicon/domain/use_cases/enrichment/group_prompt.dart';

void main() {
  const russian = GroupPrompt(studied: Language.en, native: Language.ru);
  const english = GroupPrompt(studied: Language.en, native: Language.en);

  test('classification asks for a status, a lemma and groups', () {
    const prompt = ClassifyPrompt(studied: Language.en, native: Language.ru);
    final schema = jsonEncode(prompt.responseSchema.toMap());

    expect(prompt.systemInstruction, contains('Russian-speaking person'));
    expect(prompt.systemInstruction, contains('"groups": 1 to 6'));
    expect(schema, allOf(contains('"lemma"'), contains('"transcription"')));
    expect(schema, isNot(contains('meaning')));
  });

  test('English classification asks for General American', () {
    const prompt = ClassifyPrompt(studied: Language.en, native: Language.ru);

    expect(prompt.systemInstruction, contains('studying English'));
    expect(prompt.systemInstruction, contains('General American'));
    expect(prompt.systemInstruction, contains('British and American'));
    expect(prompt.systemInstruction, isNot(contains('French')));
    expect(prompt.systemInstruction, isNot(contains('accents')));
  });

  test('French classification adds accent and elision rules', () {
    const prompt = ClassifyPrompt(studied: Language.fr, native: Language.ru);

    expect(prompt.systemInstruction, contains('studying French'));
    expect(prompt.systemInstruction, contains('standard French'));
    expect(prompt.systemInstruction, contains('"ecole" -> "école"'));
    expect(prompt.systemInstruction, contains("l'école"));
    expect(prompt.systemInstruction, isNot(contains('General American')));
    expect(prompt.systemInstruction, isNot(contains('British')));
  });

  test('only French classification asks for noun gender', () {
    String schemaFor(Language studied) => jsonEncode(
      ClassifyPrompt(
        studied: studied,
        native: Language.ru,
      ).responseSchema.toMap(),
    );

    expect(schemaFor(Language.fr), contains('"gender"'));
    expect(schemaFor(Language.en), isNot(contains('gender')));
  });

  test('a group request names the word, part of speech and sound', () {
    const group = WordGroup(
      partOfSpeech: PartOfSpeech.noun,
      transcription: '/lɛd/',
    );

    expect(
      russian.userMessage('lead', group),
      'Word: lead\nPart of speech: noun\nTranscription: /lɛd/',
    );
  });

  test('a group request tells words spelled alike apart', () {
    const group = WordGroup(
      partOfSpeech: PartOfSpeech.noun,
      transcription: '/tuʁ/',
      gender: Gender.feminine,
      hint: 'башня',
    );

    expect(
      russian.userMessage('tour', group),
      endsWith('Gender: feminine\nWhich word: башня'),
    );
  });

  test('a different native language asks for translations', () {
    expect(russian.systemInstruction, contains('"translations": 1 to 3'));
    expect(russian.systemInstruction, contains('"senses": 1 to 6'));
    expect(
      jsonEncode(russian.responseSchema.toMap()),
      allOf(contains('"translations"'), contains('"translation"')),
    );
  });

  test('the same native language leaves translations out', () {
    expect(english.systemInstruction, isNot(contains('"translations": 1')));
    expect(
      english.systemInstruction,
      contains('Do not include "translations" or example translations.'),
    );
    expect(
      jsonEncode(english.responseSchema.toMap()),
      isNot(contains('translation')),
    );
  });
}
