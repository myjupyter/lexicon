import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/domain/models/languages/fr/conjugation.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/language_profile.dart';
import 'package:lexicon/domain/use_cases/conjugation/conjugation_parser.dart';
import 'package:lexicon/domain/use_cases/conjugation/conjugation_prompt.dart';

import '../../../../testing/model_responses.dart';

void main() {
  final tables = const FrenchConjugation().requestedTables;
  final prompt = ConjugationPrompt(studied: profileFor(Language.fr));
  final parser = ConjugationParser(tables);

  test('asks for every simple tense with all its persons', () {
    final schema = prompt.responseSchema;

    expect(schema.required, [
      'present',
      'imparfait',
      'passe_simple',
      'futur',
      'conditionnel',
      'subjonctif_present',
      'subjonctif_imparfait',
      'imperatif',
    ]);
    expect(schema.properties!['present']!.required, hasLength(6));
    expect(schema.properties!['imperatif']!.required, ['tu', 'nous', 'vous']);
    for (final table in tables) {
      expect(prompt.systemInstruction, contains('"${table.key}"'));
    }
  });

  test('parses the cells in the order of the persons', () {
    final parsed = parser.parse(
      jsonEncode(conjugationResponse(prompt.responseSchema)),
    );

    expect(parsed['present']!.first.transcription, '/je/');
    expect(parsed['present']!.map((cell) => cell.text), [
      'je present',
      'tu present',
      'il present',
      'nous present',
      'vous present',
      'ils present',
    ]);
    expect(parsed['imperatif'], hasLength(3));
  });

  test('keeps a missing person empty', () {
    final response = conjugationResponse(
      prompt.responseSchema,
      only: const {'il'},
    );
    (response['present'] as Map<String, dynamic>)['tu'] = {
      'text': '—',
      'transcription': '',
    };

    final parsed = parser.parse(jsonEncode(response));

    expect(parsed['present']!.map((cell) => cell.text), [
      '',
      '',
      'il present',
      '',
      '',
      '',
    ]);
    expect(parsed['imperatif']!.map((cell) => cell.text), ['', '', '']);
  });

  final invalid = <String, void Function(Map<String, dynamic>)>{
    'a missing tense': (response) => response.remove('futur'),
    'a tense that is not an object': (response) =>
        response['futur'] = <String>[],
    'a person left out': (response) => (response['futur'] as Map).remove('je'),
    'a cell that is not text': (response) =>
        (response['futur'] as Map)['je'] = 1,
    'a form without transcription': (response) =>
        (response['futur'] as Map)['je'] = {'text': 'je ferai'},
  };
  for (final MapEntry(:key, :value) in invalid.entries) {
    test('rejects $key', () {
      final response = conjugationResponse(prompt.responseSchema);
      value(response);

      expect(() => parser.parse(jsonEncode(response)), throwsFormatException);
    });
  }

  test('rejects a response without a single form', () {
    final response = conjugationResponse(prompt.responseSchema, only: const {});

    expect(() => parser.parse(jsonEncode(response)), throwsFormatException);
  });
}
