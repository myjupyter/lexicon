import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/domain/models/gender.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/language_profile.dart';
import 'package:lexicon/domain/models/languages/fr/profile.dart';
import 'package:lexicon/domain/models/part_of_speech.dart';
import 'package:lexicon/domain/models/pipeline.dart';
import 'package:lexicon/domain/models/word_group.dart';
import 'package:lexicon/domain/models/word_variant.dart';
import 'package:lexicon/domain/use_cases/enrichment/classify_parser.dart';
import 'package:lexicon/domain/use_cases/enrichment/details_parser.dart';
import 'package:lexicon/domain/use_cases/enrichment/group_parser.dart';

import '../../../../testing/model_responses.dart';

void main() {
  Classification classify(Object? response, {Language studied = Language.en}) =>
      ClassifyParser(profileFor(studied)).parse(jsonEncode(response));

  WordVariant variantOf(Object? response) =>
      (classify(response) as ValidWord).variants.single;

  List<WordSense> senses(Object? response, {bool translations = true}) =>
      GroupParser(expectsTranslations: translations)
          .parse(jsonEncode(response));

  group('ClassifyParser', () {
    for (final (name, used, chosen) in [
      ('one', [false, true], 'suivre'),
      ('several', [true, true], null),
      ('no', [false, false], null),
    ]) {
      test('chooses by the text when $name variant is marked', () {
        final response = variantsResponse([
          for (final (index, lemma) in ['être', 'suivre'].indexed)
            {...variantResponse(lemma: lemma), 'usedInText': used[index]},
        ]);

        final parsed = const ClassifyParser(
          frenchProfile,
        ).parse(jsonEncode(response)) as ValidWord;

        expect(parsed.variants.map((each) => each.usedInText), used);
        expect(parsed.chosen?.lemma, chosen);
      });
    }

    test('rejects a phrasal verb for a French word', () {
      final response = classifyResponse(
        lemma: 'penser à',
        groups: const [('phrasal_verb', '/pɑ̃.se a/')],
      );

      expect(
        () => classify(response, studied: Language.fr),
        throwsFormatException,
      );
    });

    test('parses one variant with its lemma and groups in order', () {
      final variant = variantOf(
        classifyResponse(
          lemma: 'record',
          groups: [('noun', '/ˈrɛkərd/'), ('verb', '/rɪˈkɔrd/')],
        ),
      );

      expect(variant.lemma, 'record');
      expect(variant.hint, 'бежать');
      expect(variant.groups, const [
        WordGroup(partOfSpeech: PartOfSpeech.noun, transcription: '/ˈrɛkərd/'),
        WordGroup(partOfSpeech: PartOfSpeech.verb, transcription: '/rɪˈkɔrd/'),
      ]);
    });

    test('parses several variants without merging their groups', () {
      final word = classify(
        variantsResponse([
          variantResponse(lemma: 'lie', hint: 'лежать'),
          variantResponse(lemma: 'lie', hint: 'лгать'),
        ]),
      ) as ValidWord;

      expect(word.variants.map((variant) => variant.hint), ['лежать', 'лгать']);
      expect(word.variants.map((variant) => variant.groups.length), [1, 1]);
    });

    test('keeps the first four variants', () {
      final word = classify(
        variantsResponse([
          for (var i = 0; i < 6; i++) variantResponse(hint: '$i'),
        ]),
      ) as ValidWord;

      expect(word.variants.map((variant) => variant.hint), [
        '0',
        '1',
        '2',
        '3',
      ]);
    });

    test('reads the gender of nouns in a gendered language', () {
      final word = classify(
        variantsResponse([
          variantResponse(
            lemma: 'tour',
            gender: 'feminine',
            groups: [('noun', '/tuʁ/')],
          ),
        ]),
        studied: Language.fr,
      ) as ValidWord;

      expect(word.variants.single.groups.single.gender, Gender.feminine);
    });

    test('ignores gender outside nouns of a gendered language', () {
      final response = variantsResponse([
        variantResponse(gender: 'feminine', groups: [('noun', '/n/')]),
      ]);

      expect(variantOf(response).groups.single.gender, isNull);
    });

    for (final (name, gender) in const [
      ('an invalid', 'neuter'),
      ('a missing', null),
    ]) {
      test('rejects $name noun gender', () {
        final response = variantsResponse([
          variantResponse(gender: gender, groups: [('noun', '/tuʁ/')]),
        ]);

        expect(
          () => classify(response, studied: Language.fr),
          throwsFormatException,
        );
      });
    }

    test('keeps only unique groups', () {
      final variant = variantOf(
        classifyResponse(
          groups: [('noun', '/lɛd/'), ('noun', '/lid/'), ('noun', '/lɛd/')],
        ),
      );

      expect(variant.groups.map((group) => group.transcription), [
        '/lɛd/',
        '/lid/',
      ]);
    });

    test('keeps the first six groups', () {
      final variant = variantOf(
        classifyResponse(
          groups: [for (var i = 0; i < 8; i++) ('noun', '/$i/')],
        ),
      );

      expect(variant.groups, hasLength(6));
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
      'no variants': variantsResponse([]),
      'a blank lemma': classifyResponse(lemma: ' '),
      'a blank hint': variantsResponse([variantResponse(hint: ' ')]),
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

  group('DetailsParser', () {
    GroupDetails details(
      Object? response, {
      PartOfSpeech partOfSpeech = PartOfSpeech.noun,
    }) => DetailsParser(
      profileFor(Language.en).detailsFor(partOfSpeech)!,
      expectsTranslations: true,
    ).parse(jsonEncode(response));

    test('reads attributes and forms in the order of the spec', () {
      final result = details({
        'attributes': {'countability': 'countable'},
        'forms': {
          'counterpart': formResponse(' actress '),
          'plural': formResponse('actors'),
        },
      });

      expect(result.attributes, {'countability': 'countable'});
      expect(result.forms.keys, ['plural', 'counterpart']);
      final counterpart = result.forms['counterpart']!;
      expect(counterpart.text, 'actress');
      expect(counterpart.transcription, '/ actress /');
      expect(counterpart.examples, hasLength(2));
    });

    final missing = <String, Map<String, dynamic>>{
      'absent': {'forms': <String, dynamic>{}},
      'blank': {
        'forms': {
          'plural': {'text': ' '},
          'counterpart': null,
        },
      },
      'without a forms object': {},
    };

    missing.forEach((name, forms) {
      test('accepts forms that are $name', () {
        final result = details({
          'attributes': {'countability': 'uncountable'},
          ...forms,
        });

        expect(result.forms, isEmpty);
      });
    });

    final invalid = <String, Object?>{
      'an unknown attribute value': {
        'attributes': {'countability': 'sometimes'},
      },
      'a missing attribute': {'attributes': <String, dynamic>{}},
      'no attributes': {'forms': <String, dynamic>{}},
      'a form that is not text': {
        'attributes': {'countability': 'countable'},
        'forms': {'plural': 'actors'},
      },
      'a form without a transcription': {
        'attributes': {'countability': 'countable'},
        'forms': {
          'plural': {...formResponse('actors'), 'transcription': ''},
        },
      },
      'a form without examples': {
        'attributes': {'countability': 'countable'},
        'forms': {
          'plural': {...formResponse('actors'), 'examples': <Object>[]},
        },
      },
    };

    invalid.forEach((name, response) {
      test('rejects $name', () {
        expect(() => details(response), throwsFormatException);
      });
    });
  });
}
