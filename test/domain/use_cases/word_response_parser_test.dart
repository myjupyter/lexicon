import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/domain/models/analysis_result.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/word_entry.dart';
import 'package:lexicon/domain/use_cases/word_response_parser.dart';

import '../../../testing/model_responses.dart';

void main() {
  AnalysisResult parse(Object? response, {bool expectsTranslations = true}) =>
      WordResponseParser(
        expectsTranslations: expectsTranslations,
        buildEntry:
            ({required lemma, required transcription, required senses}) =>
                WordEntry(
                  id: 'id',
                  enteredWord: 'ran',
                  lemma: lemma,
                  transcription: transcription,
                  studiedLanguage: Language.en,
                  nativeLanguage: Language.ru,
                  senses: senses,
                  modelId: 'test-model',
                  createdAt: DateTime(2026),
                ),
      ).parse(jsonEncode(response));

  Map<String, dynamic> responseWithSense(Map<String, dynamic> changes) {
    final response = okResponse();
    (response['senses'] as List).first.addAll(changes);
    return response;
  }

  test('parses a valid entry with translations', () {
    final entry = (parse(okResponse()) as Analyzed).entry;

    expect(entry.lemma, 'run');
    expect(entry.senses.single.translations, ['бежать']);
    expect(entry.senses.single.examples, hasLength(2));
    expect(
      entry.senses.single.examples.first.translation,
      'Я бегаю каждый день.',
    );
  });

  test('parses a valid entry without translations', () {
    final result = parse(
      okResponse(withTranslations: false),
      expectsTranslations: false,
    );

    expect((result as Analyzed).entry.senses.single.translations, isEmpty);
  });

  test('parses every other status', () {
    expect(
      parse({'status': 'misspelled', 'suggestion': 'receive'}),
      const Misspelled('receive'),
    );
    expect(parse({'status': 'wrong_language'}), const WrongLanguage());
    expect(parse({'status': 'not_a_word'}), const NotAWord());
  });

  final invalidResponses = <String, Object?>{
    'a missing suggestion': {'status': 'misspelled'},
    'an unknown status': {'status': 'maybe'},
    'a non-object response': ['ok'],
    'a blank lemma': {...okResponse(), 'lemma': ' '},
    'a missing transcription': {...okResponse(), 'transcription': null},
    'no senses': {...okResponse(), 'senses': []},
    'too many senses': {
      ...okResponse(),
      'senses': List.filled(6, (okResponse()['senses'] as List).first),
    },
    'too few examples': okResponse(exampleCount: 1),
    'too many examples': okResponse(exampleCount: 4),
    'missing translations': okResponse(withTranslations: false),
    'a blank meaning': responseWithSense({'meaning': ''}),
    'an unknown part of speech': responseWithSense({'partOfSpeech': 'x'}),
  };

  invalidResponses.forEach((name, response) {
    test('rejects $name', () {
      expect(() => parse(response), throwsFormatException);
    });
  });

  test('rejects unexpected translations', () {
    expect(
      () => parse(okResponse(), expectsTranslations: false),
      throwsFormatException,
    );
  });

  test('rejects malformed JSON', () {
    final parser = WordResponseParser(
      expectsTranslations: true,
      buildEntry: ({required lemma, required transcription, required senses}) =>
          throw UnimplementedError(),
    );

    expect(() => parser.parse('{"status": "o'), throwsFormatException);
  });
}
