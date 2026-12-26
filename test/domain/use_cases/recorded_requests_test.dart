import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/domain/models/json_schema.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/language_profile.dart';
import 'package:lexicon/domain/models/part_of_speech.dart';
import 'package:lexicon/domain/use_cases/conjugation/conjugation_prompt.dart';
import 'package:lexicon/domain/use_cases/enrichment/classify_prompt.dart';
import 'package:lexicon/domain/use_cases/enrichment/details_prompt.dart';

void expectRecorded(
  String name,
  String systemInstruction,
  JsonSchema responseSchema,
) {
  final file = File('test/domain/use_cases/recorded_requests/$name.txt');
  final request =
      '$systemInstruction\n---\n'
      '${const JsonEncoder.withIndent('  ').convert(responseSchema.toMap())}\n';
  if (autoUpdateGoldenFiles) {
    file
      ..createSync(recursive: true)
      ..writeAsStringSync(request);
  }
  expect(request, file.readAsStringSync());
}

void main() {
  for (final studied in Language.studiable) {
    for (final native in [Language.ru, Language.en]) {
      final languages = '${studied.code}_${native.code}';

      test('classification request for $languages', () {
        final prompt = ClassifyPrompt(studied: studied, native: native);

        expectRecorded(
          'classify_$languages',
          prompt.systemInstruction,
          prompt.responseSchema,
        );
      });

      for (final partOfSpeech in PartOfSpeech.values) {
        final spec = profileFor(studied).detailsFor(partOfSpeech);
        if (spec == null) continue;

        test('${partOfSpeech.code} details request for $languages', () {
          final prompt = DetailsPrompt(
            studied: studied,
            native: native,
            spec: spec,
          );

          expectRecorded(
            'details_${partOfSpeech.code}_$languages',
            prompt.systemInstruction,
            prompt.responseSchema,
          );
        });
      }
    }
  }

  test('French conjugation request', () {
    final prompt = ConjugationPrompt(
      studied: Language.fr,
      tables: profileFor(Language.fr).conjugation!.requestedTables,
    );

    expectRecorded(
      'conjugation_fr',
      prompt.systemInstruction,
      prompt.responseSchema,
    );
  });

  test('English conjugation makes no request', () {
    expect(profileFor(Language.en).conjugation!.requestedTables, isEmpty);
  });
}
