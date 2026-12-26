import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/domain/models/part_of_speech.dart';
import 'package:lexicon/domain/models/pipeline.dart';
import 'package:lexicon/domain/models/word_group.dart';
import 'package:lexicon/domain/use_cases/enrichment/classify_parser.dart';
import 'package:lexicon/domain/use_cases/enrichment/group_parser.dart';

import '../../../../testing/model_responses.dart';

void main() {
  Classification classify(Object? response) =>
      const ClassifyParser().parse(jsonEncode(response));

  List<WordSense> senses(Object? response, {bool translations = true}) =>
      GroupParser(expectsTranslations: translations)
          .parse(jsonEncode(response));

  group('ClassifyParser', () {
    test('parses the lemma and groups in order', () {
      final word = classify(
        classifyResponse(
          lemma: 'record',
          groups: [('noun', '/ˈrɛkərd/'), ('verb', '/rɪˈkɔrd/')],
        ),
      ) as ValidWord;

      expect(word.lemma, 'record');
      expect(word.groups, const [
        WordGroup(partOfSpeech: PartOfSpeech.noun, transcription: '/ˈrɛkərd/'),
        WordGroup(partOfSpeech: PartOfSpeech.verb, transcription: '/rɪˈkɔrd/'),
      ]);
    });

    test('keeps only unique groups', () {
      final word = classify(
        classifyResponse(
          groups: [('noun', '/lɛd/'), ('noun', '/lid/'), ('noun', '/lɛd/')],
        ),
      ) as ValidWord;

      expect(word.groups.map((group) => group.transcription), [
        '/lɛd/',
        '/lid/',
      ]);
    });

    test('keeps the first six groups', () {
      final word = classify(
        classifyResponse(
          groups: [for (var i = 0; i < 8; i++) ('noun', '/$i/')],
        ),
      ) as ValidWord;

      expect(word.groups, hasLength(6));
    });

    test('parses every other status', () {
      final misspelled = classify({
        'status': 'misspelled',
        'suggestion': 'receive',
      }) as RejectedInput;

      expect(misspelled.reason, StepError.misspelled);
      expect(misspelled.suggestion, 'receive');
      expect(
        (classify({'status': 'wrong_language'}) as RejectedInput).reason,
        StepError.wrongLanguage,
      );
      expect(
        (classify({'status': 'not_a_word'}) as RejectedInput).reason,
        StepError.notAWord,
      );
    });

    final invalid = <String, Object?>{
      'a missing suggestion': {'status': 'misspelled'},
      'an unknown status': {'status': 'maybe'},
      'a non-object response': ['ok'],
      'a blank lemma': {...classifyResponse(), 'lemma': ' '},
      'no groups': classifyResponse(groups: []),
      'an unknown part of speech': classifyResponse(groups: [('x', '/x/')]),
      'a blank transcription': classifyResponse(groups: [('noun', '')]),
    };

    invalid.forEach((name, response) {
      test('rejects $name', () {
        expect(() => classify(response), throwsFormatException);
      });
    });
  });

  group('GroupParser', () {
    test('parses senses with translations', () {
      final sense = senses(groupResponse()).single;

      expect(sense.translations, ['бежать']);
      expect(sense.examples.first.translation, 'Я бегаю каждый день.');
    });

    test('parses senses without translations', () {
      final response = groupResponse(withTranslations: false);

      expect(
        senses(response, translations: false).single.translations,
        isEmpty,
      );
    });

    test('keeps the first six senses', () {
      final result = senses(groupResponse(senseCount: 8));

      expect(result, hasLength(6));
      expect(result.last.meaning, 'Значение 6.');
    });

    final invalid = <String, Object?>{
      'no senses': groupResponse(senseCount: 0),
      'too few examples': groupResponse(exampleCount: 1),
      'too many examples': groupResponse(exampleCount: 4),
      'missing translations': groupResponse(withTranslations: false),
    };

    invalid.forEach((name, response) {
      test('rejects $name', () {
        expect(() => senses(response), throwsFormatException);
      });
    });

    test('rejects unexpected translations', () {
      expect(
        () => senses(groupResponse(), translations: false),
        throwsFormatException,
      );
    });
  });
}
