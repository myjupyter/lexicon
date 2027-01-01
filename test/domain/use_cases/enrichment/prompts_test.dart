import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/domain/models/gender.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/part_of_speech.dart';
import 'package:lexicon/domain/models/word_group.dart';
import 'package:lexicon/domain/use_cases/enrichment/classify_prompt.dart';
import 'package:lexicon/domain/use_cases/enrichment/group_prompt.dart';
import 'package:lexicon/domain/use_cases/enrichment/group_message.dart';
import 'package:lexicon/domain/use_cases/enrichment/details_prompt.dart';
import 'package:lexicon/domain/models/language_profile.dart';

void main() {
  test('asks to mark the variants the text means only with a text', () {
    ClassifyPrompt prompt({required bool withText}) => ClassifyPrompt(
      studied: profileFor(Language.fr),
      native: Language.ru,
      withText: withText,
    );
    String schema(ClassifyPrompt prompt) =>
        jsonEncode(prompt.responseSchema.toMap());

    final typed = prompt(withText: false);
    final picked = prompt(withText: true);

    expect(typed.systemInstruction, isNot(contains('usedInText')));
    expect(schema(typed), isNot(contains('usedInText')));
    expect(picked.systemInstruction, contains('"Text:"'));
    expect(schema(picked), contains('"usedInText":{"type":"boolean"}'));
  });

  const russian = GroupPrompt(studied: Language.en, native: Language.ru);
  const english = GroupPrompt(studied: Language.en, native: Language.en);

  test('classification asks for a status, a lemma and groups', () {
    final prompt = ClassifyPrompt(
      studied: profileFor(Language.en),
      native: Language.ru,
    );
    final schema = jsonEncode(prompt.responseSchema.toMap());

    expect(prompt.systemInstruction, contains('Russian-speaking person'));
    expect(prompt.systemInstruction, contains('"groups": 1 to 6'));
    expect(schema, allOf(contains('"lemma"'), contains('"transcription"')));
    expect(schema, isNot(contains('meaning')));
  });

  test('English classification asks for General American', () {
    final prompt = ClassifyPrompt(
      studied: profileFor(Language.en),
      native: Language.ru,
    );

    expect(prompt.systemInstruction, contains('studying English'));
    expect(prompt.systemInstruction, contains('General American'));
    expect(prompt.systemInstruction, contains('British and American'));
    expect(prompt.systemInstruction, isNot(contains('French')));
    expect(prompt.systemInstruction, isNot(contains('accents')));
  });

  test('French classification adds accent and elision rules', () {
    final prompt = ClassifyPrompt(
      studied: profileFor(Language.fr),
      native: Language.ru,
    );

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
        studied: profileFor(studied),
        native: Language.ru,
      ).responseSchema.toMap(),
    );

    expect(schemaFor(Language.fr), contains('"gender"'));
    expect(schemaFor(Language.en), isNot(contains('gender')));
  });

  test('only English is offered phrasal verbs', () {
    String requestFor(Language studied) {
      final prompt = ClassifyPrompt(
        studied: profileFor(studied),
        native: Language.ru,
      );
      return '${prompt.systemInstruction}'
          '${jsonEncode(prompt.responseSchema.toMap())}';
    }

    expect(requestFor(Language.en), contains('phrasal_verb'));
    expect(requestFor(Language.fr), isNot(contains('phrasal')));
    expect(requestFor(Language.fr), contains('("penser à") is a "verb"'));
  });

  test('a group request names the word, part of speech and sound', () {
    const group = WordGroup(
      partOfSpeech: PartOfSpeech.noun,
      transcription: '/lɛd/',
    );

    expect(
      groupMessage('lead', group),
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
      groupMessage('tour', group),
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

  test('sense notes leave word forms and countability to the details', () {
    expect(russian.systemInstruction, isNot(contains('irregular forms')));
    expect(russian.systemInstruction, isNot(contains('countability')));
    expect(russian.systemInstruction, contains('prepositions or patterns'));
  });

  DetailsPrompt details(
    Language studied,
    PartOfSpeech partOfSpeech, {
    Language native = Language.ru,
  }) => DetailsPrompt(
    studied: profileFor(studied),
    native: native,
    spec: profileFor(studied).detailsFor(partOfSpeech)!,
  );

  test('a details request is built from the spec', () {
    final prompt = details(Language.fr, PartOfSpeech.verb);
    final schema = prompt.responseSchema.toMap();
    final properties = schema['properties'] as Map<String, dynamic>;

    expect(
      prompt.systemInstruction,
      contains('"auxiliary": avoir, être, both'),
    );
    expect(prompt.systemInstruction, contains('"past_participle"'));
    expect(schema['required'], ['attributes', 'forms']);
    expect((properties['attributes'] as Map)['required'], [
      'group',
      'auxiliary',
      'pronominal',
    ]);
    expect(properties['forms'], isNot(contains('required')));
  });

  test('a spec without attributes asks for forms only', () {
    final prompt = details(Language.en, PartOfSpeech.adjective);

    expect(prompt.systemInstruction, isNot(contains('"attributes"')));
    expect(
      jsonEncode(prompt.responseSchema.toMap()),
      isNot(contains('attrib')),
    );
  });

  test('every form is asked with its sound and examples', () {
    final prompt = details(Language.en, PartOfSpeech.verb);
    final schema = jsonEncode(prompt.responseSchema.toMap());

    expect(prompt.systemInstruction, contains('IPA of the form'));
    expect(prompt.systemInstruction, contains('General American'));
    expect(prompt.systemInstruction, contains('natural Russian translation'));
    expect(
      schema,
      allOf(contains('"transcription"'), contains('"translation"')),
    );
  });

  test('examples of forms are not translated into the same language', () {
    final prompt = details(Language.en, PartOfSpeech.verb, native: Language.en);

    expect(prompt.systemInstruction, contains('Do not translate'));
    expect(
      jsonEncode(prompt.responseSchema.toMap()),
      isNot(contains('translation')),
    );
  });
}
