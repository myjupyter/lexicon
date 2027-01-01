import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lexicon/data/repositories/context_repository.dart';
import 'package:lexicon/data/repositories/pipeline_repository.dart';
import 'package:lexicon/data/services/ai/openai_compatible_model.dart';
import 'package:lexicon/data/services/local_storage/app_database.dart';
import 'package:lexicon/domain/models/ai_provider.dart';
import 'package:lexicon/domain/models/json_schema.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/language_model.dart';
import 'package:lexicon/domain/models/pipeline.dart';
import 'package:lexicon/domain/models/source_context.dart';
import 'package:lexicon/domain/use_cases/context/text_translator.dart';
import 'package:lexicon/domain/use_cases/context/translation_pipeline.dart';
import 'package:lexicon/domain/use_cases/enrichment/enrichment.dart';
import 'package:lexicon/domain/use_cases/pipeline/pipeline_worker.dart';

import '../../../../testing/fakes.dart';

const schema = JsonSchema.object(
  required: ['word'],
  properties: {
    'word': JsonSchema.string(),
    'gender': JsonSchema.string(enumValues: ['m', 'f']),
    'forms': JsonSchema.array(
      maxItems: 2,
      items: JsonSchema.object(properties: {'form': JsonSchema.string()}),
    ),
  },
);

void main() {
  final requests = <http.Request>[];

  setUp(requests.clear);

  OpenAiCompatibleModel model({
    AiProvider provider = openAiProvider,
    int status = 200,
    Object body = const {},
    String? apiKey = 'sk-test',
  }) => OpenAiCompatibleModel(
    provider: provider,
    keyStore: FakeKeyStore(apiKey),
    client: MockClient((request) async {
      requests.add(request);
      return http.Response.bytes(utf8.encode(jsonEncode(body)), status);
    }),
  );

  Map<String, dynamic> answer(
    String? content, {
    String finishReason = 'stop',
    String? refusal,
  }) => {
    'choices': [
      {
        'finish_reason': finishReason,
        'message': {'content': content, 'refusal': ?refusal},
      },
    ],
  };

  Future<String> generate(OpenAiCompatibleModel model) => model.generateJson(
    modelId: 'gpt-next',
    systemInstruction: 'Explain the word.',
    userMessage: 'run',
    responseSchema: schema,
  );

  Map<String, dynamic> sent() =>
      jsonDecode(requests.single.body) as Map<String, dynamic>;

  test('sends the messages, key, limit and strict schema', () async {
    await generate(model(body: answer('{"word":"run"}')));

    final request = requests.single;
    expect(
      request.url.toString(),
      'https://api.openai.com/v1/chat/completions',
    );
    expect(request.headers['Authorization'], 'Bearer sk-test');
    expect(request.followRedirects, isFalse);
    final body = sent();
    expect(body['model'], 'gpt-next');
    expect(body['messages'], [
      {'role': 'system', 'content': 'Explain the word.'},
      {'role': 'user', 'content': 'run'},
    ]);
    expect(body['max_completion_tokens'], 8192);
    expect(body.containsKey('temperature'), isFalse);
    final format = body['response_format'] as Map;
    expect(format['type'], 'json_schema');
    expect((format['json_schema'] as Map)['strict'], isTrue);
  });

  test('converts the schema to the strict form', () async {
    await generate(model(body: answer('{"word":"run"}')));

    final format = sent()['response_format'] as Map;
    expect((format['json_schema'] as Map)['schema'], {
      'type': 'object',
      'properties': {
        'word': {'type': 'string'},
        'gender': {
          'type': ['string', 'null'],
          'enum': ['m', 'f', null],
        },
        'forms': {
          'type': ['array', 'null'],
          'items': {
            'type': 'object',
            'properties': {
              'form': {
                'type': ['string', 'null'],
              },
            },
            'required': ['form'],
            'additionalProperties': false,
          },
          'maxItems': 2,
        },
      },
      'required': ['word', 'gender', 'forms'],
      'additionalProperties': false,
    });
  });

  test('drops null values from the answer', () async {
    final result = await generate(
      model(
        body: answer('{"word":"run","gender":null,"forms":[{"form":null}]}'),
      ),
    );

    expect(jsonDecode(result), {
      'word': 'run',
      'forms': [<String, dynamic>{}],
    });
  });

  test('returns an answer that is not JSON as it is', () async {
    expect(await generate(model(body: answer('sorry'))), 'sorry');
  });

  final answers = <String, (Map<String, dynamic>, Matcher)>{
    'a refusal': (answer(null, refusal: 'no'), isA<Blocked>()),
    'a content filter': (
      answer('', finishReason: 'content_filter'),
      isA<Blocked>(),
    ),
    'a truncated answer': (
      answer('{"wo', finishReason: 'length'),
      isA<Truncated>(),
    ),
    'an empty answer': (answer('  '), isA<EmptyResponse>()),
  };
  answers.forEach((name, expected) {
    test('reports $name', () {
      expect(generate(model(body: expected.$1)), throwsA(expected.$2));
    });
  });

  Map<String, dynamic> error(String code, [String message = 'failed']) => {
    'error': {'code': code, 'message': message},
  };

  final errors = <String, (int, Object, Matcher)>{
    'a wrong key': (401, error('invalid_api_key'), isA<InvalidKey>()),
    'an empty balance': (429, error('insufficient_quota'), isA<InvalidKey>()),
    'exhausted credit': (
      429,
      error('credit_balance_exhausted'),
      isA<InvalidKey>(),
    ),
    'a rate limit': (429, error('rate_limit_exceeded'), isA<RateLimited>()),
    'an unknown model': (
      404,
      error('model_not_found'),
      isA<ModelUnavailable>(),
    ),
    'an unsupported region': (
      403,
      error('unsupported_country_region_territory'),
      isA<RegionUnsupported>(),
    ),
    'a bad request': (400, error('invalid_request'), isA<ServerError>()),
    'a server failure': (
      503,
      error('server_is_overloaded'),
      isA<ServerError>(),
    ),
  };
  errors.forEach((name, expected) {
    test('maps $name', () {
      final (status, body, matcher) = expected;

      expect(generate(model(status: status, body: body)), throwsA(matcher));
    });
  });

  test('reports no network', () {
    final offline = OpenAiCompatibleModel(
      provider: openAiProvider,
      keyStore: FakeKeyStore('sk-test'),
      client: MockClient((_) => throw http.ClientException('offline')),
    );

    expect(generate(offline), throwsA(isA<Network>()));
  });

  test('sends nothing without a required key', () async {
    await expectLater(
      generate(model(apiKey: null)),
      throwsA(isA<InvalidKey>()),
    );

    expect(requests, isEmpty);
  });

  test('verifies a key with the free model list', () async {
    await model().verifyKey('sk-new');

    expect(requests.single.method, 'GET');
    expect(requests.single.url.toString(), 'https://api.openai.com/v1/models');
    expect(requests.single.headers['Authorization'], 'Bearer sk-new');
  });

  test('lists only text models', () async {
    final listed = await model(
      body: {
        'data': [
          for (final id in [
            'gpt-6-sol',
            'gpt-6-luna',
            'gpt-image-2',
            'gpt-realtime-2',
            'gpt-transcribe',
            'text-embedding-3-small',
            'omni-moderation-latest',
            'o3',
          ])
            {'id': id},
        ],
      },
    ).listTextModels();

    expect(listed, ['gpt-6-luna', 'gpt-6-sol', 'o3']);
  });

  test('checks the chosen model with a small request', () async {
    await model(body: answer('{"reply":"ok"}')).checkModel('gpt-next');

    expect(sent()['model'], 'gpt-next');
    expect(sent()['max_completion_tokens'], 256);
  });

  for (final body in <Object>[
    <String, dynamic>{},
    {'models': <Object>[]},
    {'choices': <Object>[]},
  ]) {
    test('a check fails on the reply $body', () {
      expect(
        model(body: body).checkModel('gpt-next'),
        throwsA(isA<EmptyResponse>()),
      );
    });
  }

  test('a rejected check means the model is unavailable', () {
    expect(
      model(status: 400, body: error('unsupported')).checkModel('gpt-next'),
      throwsA(isA<ModelUnavailable>()),
    );
  });

  group('JSON only', () {
    test('writes the schema into the instruction', () async {
      await generate(
        model(provider: deepSeekProvider, body: answer('{"word":"run"}')),
      );

      final body = sent();
      expect(body['response_format'], {'type': 'json_object'});
      expect(body['max_tokens'], 8192);
      expect(body['thinking'], {'type': 'disabled'});
      final message = (body['messages'] as List).first as Map;
      final instruction = message['content'] as String;
      expect(instruction, startsWith('Explain the word.'));
      expect(instruction, contains(jsonEncode(schema.toMap())));
    });

    test('an invalid answer is retried once and then reported', () async {
      final database = AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final contexts = ContextRepository(database);
      final pipeline = PipelineRepository(database);
      final adapter = model(
        provider: deepSeekProvider,
        body: answer('{"unexpected":true}'),
      );
      final worker = PipelineWorker(
        store: pipeline,
        pipelines: [
          translationPipeline(
            translator: TextTranslator(
              ModelRequests(settings: fakeSettings(model: adapter)),
            ),
            contexts: contexts,
          ),
        ],
      );
      addTearDown(worker.dispose);
      await contexts.save(
        SourceContext(
          id: 'text',
          studiedLanguage: Language.en,
          nativeLanguage: Language.ru,
          text: 'He gave up.',
          createdAt: DateTime(2026),
        ),
      );
      await pipeline.insertRun(
        PipelineRun(
          id: 'run',
          subject: const Subject(contextSubjectType, 'text'),
          type: translatePipeline,
          createdAt: DateTime(2026),
          lane: 'en',
        ),
        const [NewStep(translateStep)],
      );

      await worker.wake();

      final run = await pipeline.findRunForSubject(
        const Subject(contextSubjectType, 'text'),
        translatePipeline,
      );
      expect(run!.status, PipelineStatus.failed);
      expect(run.error, StepError.invalidOutput);
      expect(requests, hasLength(2));
    });
  });

  test('verifies a GLM key with a minimal request', () async {
    await model(provider: glmProvider).verifyKey('glm-key');

    expect(
      requests.single.url.toString(),
      'https://api.z.ai/api/paas/v4/chat/completions',
    );
    expect(sent()['max_tokens'], 1);
  });

  test('asks no model list from a provider without one', () async {
    expect(await model(provider: glmProvider).listTextModels(), isEmpty);
    expect(requests, isEmpty);
  });

  final glmErrors = <String, (int, String, Matcher)>{
    'an empty balance': (429, '1113', isA<InvalidKey>()),
    'a rate limit': (429, '1302', isA<RateLimited>()),
    'an unknown model': (400, '1211', isA<ModelUnavailable>()),
    'filtered input': (400, '1301', isA<Blocked>()),
  };
  glmErrors.forEach((name, expected) {
    test('maps $name from GLM', () {
      final (status, code, matcher) = expected;

      expect(
        generate(
          model(provider: glmProvider, status: status, body: error(code)),
        ),
        throwsA(matcher),
      );
    });
  });

  final filtered = <AiProvider, (List<Map<String, Object>>, List<String>)>{
    mistralProvider: (
      [
        {'id': 'mistral-large-latest'},
        {'id': 'mistral-embed'},
        {'id': 'mistral-ocr-4'},
        {
          'id': 'voxtral-mini',
          'capabilities': {'completion_chat': false},
        },
      ],
      ['mistral-large-latest'],
    ),
    deepSeekProvider: (
      [
        {
          'id': 'deepseek-flash',
          'output_modalities': ['text'],
        },
        {
          'id': 'deepseek-speech',
          'output_modalities': ['audio'],
        },
      ],
      ['deepseek-flash'],
    ),
  };
  filtered.forEach((provider, expected) {
    test('lists only text models of ${provider.name}', () async {
      final (data, ids) = expected;

      final listed = await model(
        provider: provider,
        body: {'data': data},
      ).listTextModels();

      expect(listed, ids);
    });
  });

  group('custom server', () {
    final server = customProvider.at('http://localhost:11434/v1');

    OpenAiCompatibleModel serverRejecting(int status) => OpenAiCompatibleModel(
      provider: server,
      keyStore: FakeKeyStore(),
      client: MockClient((request) async {
        requests.add(request);
        return request.body.contains('json_schema')
            ? http.Response('{"error":"unsupported"}', status)
            : http.Response(jsonEncode(answer('{"word":"run"}')), 200);
      }),
    );

    test('sends no key when there is none and waits 180 seconds', () async {
      await generate(
        model(provider: server, apiKey: null, body: answer('{"word":"run"}')),
      );

      expect(server.timeout, const Duration(seconds: 180));
      expect(requests.single.headers.containsKey('Authorization'), isFalse);
      expect(
        requests.single.url.toString(),
        'http://localhost:11434/v1/chat/completions',
      );
    });

    for (final status in [400, 422]) {
      test('falls back to JSON only after a $status', () async {
        final result = await generate(serverRejecting(status));

        expect(result, '{"word":"run"}');
        expect(requests, hasLength(2));
        expect(requests.last.body, contains('json_object'));
      });
    }

    test('does not fall back after a server failure', () async {
      await expectLater(
        generate(serverRejecting(500)),
        throwsA(isA<ServerError>()),
      );

      expect(requests, hasLength(1));
    });

    test('a hosted provider does not fall back', () async {
      await expectLater(
        generate(model(status: 400, body: error('invalid_request'))),
        throwsA(isA<ServerError>()),
      );

      expect(requests, hasLength(1));
    });

    test('lists nothing for a server without models', () async {
      final listed = await model(
        provider: server,
        body: {'object': 'list', 'data': null},
      ).listTextModels();

      expect(listed, isEmpty);
    });

    test('does not read the native LM Studio list', () {
      expect(
        model(provider: server, body: {'models': <Object>[]}).listTextModels(),
        throwsA(isA<EmptyResponse>()),
      );
    });

    test('lists every model of the server', () async {
      final listed = await model(
        provider: server,
        body: {
          'data': [
            {'id': 'nomic-embed-text'},
            {'id': 'llama3'},
          ],
        },
      ).listTextModels();

      expect(listed, ['llama3', 'nomic-embed-text']);
    });
  });
}
