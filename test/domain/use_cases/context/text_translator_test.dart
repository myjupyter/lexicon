import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/domain/models/json_schema.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/language_model.dart';
import 'package:lexicon/domain/models/pipeline.dart';
import 'package:lexicon/domain/use_cases/context/text_translator.dart';
import 'package:lexicon/domain/use_cases/enrichment/enrichment.dart';

import '../../../../testing/fakes.dart';

class FakeModel implements LanguageModel {
  final messages = <String>[];
  Object response = {'translation': ' Он сдался. '};

  @override
  Future<String> generateJson({
    required String modelId,
    required String systemInstruction,
    required String userMessage,
    required JsonSchema responseSchema,
  }) async {
    messages.add(userMessage);
    if (response case final LanguageModelException failure) throw failure;
    return jsonEncode(response);
  }
}

void main() {
  late FakeModel model;

  setUp(() => model = FakeModel());

  Future<TextTranslation> translate({
    String? apiKey = 'secret-1234',
    Language native = Language.ru,
  }) => TextTranslator(
    ModelRequests(
      model: model,
      settings: fakeSettings(apiKey: apiKey),
    ),
  ).translate('He gave up.', studied: Language.en, native: native);

  Matcher failsWith(StepError error) =>
      isA<TranslationFailed>().having((failed) => failed.error, 'error', error);

  test('sends the whole text and returns its translation', () async {
    final result = await translate();

    expect((result as Translated).translation, 'Он сдался.');
    expect(model.messages, ['He gave up.']);
  });

  test('requests nothing when the languages are the same', () async {
    final result = await translate(native: Language.en);

    expect(result, isA<TranslationNotNeeded>());
    expect(model.messages, isEmpty);
  });

  test('rejects an empty translation', () async {
    model.response = {'translation': '  '};

    expect(await translate(), failsWith(StepError.invalidOutput));
  });

  for (final (failure, error) in const [
    (Network(), StepError.network),
    (InvalidKey(), StepError.invalidKey),
    (RateLimited(), StepError.rateLimited),
    (Blocked(), StepError.blocked),
  ]) {
    test('reports $failure as ${error.name}', () async {
      model.response = failure;

      expect(await translate(), failsWith(error));
    });
  }

  test('sends nothing without a key', () async {
    expect(await translate(apiKey: null), failsWith(StepError.missingKey));
    expect(model.messages, isEmpty);
  });
}
