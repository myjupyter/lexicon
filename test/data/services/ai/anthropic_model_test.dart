import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lexicon/data/services/ai/anthropic_model.dart';
import 'package:lexicon/domain/models/ai_provider.dart';
import 'package:lexicon/domain/models/json_schema.dart';
import 'package:lexicon/domain/models/language_model.dart';

import '../../../../testing/fakes.dart';

const schema = JsonSchema.object(
  required: ['word'],
  properties: {
    'word': JsonSchema.string(),
    'forms': JsonSchema.array(
      minItems: 3,
      maxItems: 5,
      items: JsonSchema.object(
        properties: {
          'kind': JsonSchema.string(enumValues: ['past']),
        },
      ),
    ),
  },
);

void main() {
  final requests = <http.Request>[];

  setUp(requests.clear);

  AnthropicModel model({
    int status = 200,
    List<Object> bodies = const [<String, dynamic>{}],
    String? apiKey = 'sk-ant',
  }) => AnthropicModel(
    provider: anthropicProvider,
    keyStore: FakeKeyStore(apiKey),
    client: MockClient((request) async {
      requests.add(request);
      final body = bodies[(requests.length - 1) % bodies.length];
      return http.Response.bytes(utf8.encode(jsonEncode(body)), status);
    }),
  );

  Map<String, dynamic> answer(String text, {String stopReason = 'end_turn'}) =>
      {
        'stop_reason': stopReason,
        'content': [
          {'type': 'thinking', 'thinking': ''},
          {'type': 'text', 'text': text},
        ],
      };

  Future<String> generate(AnthropicModel model) => model.generateJson(
    modelId: 'claude-next',
    systemInstruction: 'Explain the word.',
    userMessage: 'run',
    responseSchema: schema,
  );

  Map<String, dynamic> sent() =>
      jsonDecode(requests.single.body) as Map<String, dynamic>;

  test('sends the messages, headers and limit', () async {
    final result = await generate(model(bodies: [answer('{"word":"run"}')]));

    expect(result, '{"word":"run"}');
    final request = requests.single;
    expect(request.url.toString(), 'https://api.anthropic.com/v1/messages');
    expect(request.headers['x-api-key'], 'sk-ant');
    expect(request.headers['anthropic-version'], '2026-10-21');
    final body = sent();
    expect(body['model'], 'claude-next');
    expect(body['max_tokens'], 16000);
    expect(body['system'], 'Explain the word.');
    expect(body['messages'], [
      {'role': 'user', 'content': 'run'},
    ]);
    expect(body.containsKey('temperature'), isFalse);
  });

  test('converts the schema to what Anthropic accepts', () async {
    await generate(model(bodies: [answer('{"word":"run"}')]));

    expect((sent()['output_config'] as Map)['format'], {
      'type': 'json_schema',
      'schema': {
        'type': 'object',
        'properties': {
          'word': {'type': 'string'},
          'forms': {
            'type': 'array',
            'items': {
              'type': 'object',
              'properties': {
                'kind': {
                  'type': 'string',
                  'enum': ['past'],
                },
              },
              'additionalProperties': false,
            },
            'minItems': 1,
          },
        },
        'required': ['word'],
        'additionalProperties': false,
      },
    });
  });

  final answers = <String, (Map<String, dynamic>, Matcher)>{
    'a refusal': (answer('', stopReason: 'refusal'), isA<Blocked>()),
    'a truncated answer': (
      answer('{"wo', stopReason: 'max_tokens'),
      isA<Truncated>(),
    ),
    'a full context window': (
      answer('{"wo', stopReason: 'model_context_window_exceeded'),
      isA<Truncated>(),
    ),
    'an unmatched schema': (
      answer('{}', stopReason: 'schema_enforcement_failed'),
      isA<EmptyResponse>(),
    ),
    'an empty answer': (answer(' '), isA<EmptyResponse>()),
  };
  answers.forEach((name, expected) {
    test('reports $name', () {
      expect(generate(model(bodies: [expected.$1])), throwsA(expected.$2));
    });
  });

  Map<String, dynamic> error(String type, [String message = 'failed']) => {
    'type': 'error',
    'error': {'type': type, 'message': message},
  };

  final errors = <String, (int, Object, Matcher)>{
    'a wrong key': (401, error('authentication_error'), isA<InvalidKey>()),
    'a billing problem': (402, error('billing_error'), isA<InvalidKey>()),
    'an empty balance': (
      400,
      error('invalid_request_error', 'Your credit balance is too low'),
      isA<InvalidKey>(),
    ),
    'a reached spend cap': (
      429,
      {
        'error': {
          'details': {'error_code': 'enforced_spend_limit_reached'},
        },
      },
      isA<InvalidKey>(),
    ),
    'a rate limit': (429, error('rate_limit_error'), isA<RateLimited>()),
    'an unknown model': (
      404,
      error('not_found_error'),
      isA<ModelUnavailable>(),
    ),
    'an unsupported region': (
      403,
      error('permission_error', 'Not available in your region'),
      isA<RegionUnsupported>(),
    ),
    'an overload': (529, error('overloaded_error'), isA<ServerError>()),
  };
  errors.forEach((name, expected) {
    test('maps $name', () {
      final (status, body, matcher) = expected;

      expect(generate(model(status: status, bodies: [body])), throwsA(matcher));
    });
  });

  test('sends nothing without a key', () async {
    await expectLater(
      generate(model(apiKey: null)),
      throwsA(isA<InvalidKey>()),
    );

    expect(requests, isEmpty);
  });

  test('verifies a key with the model list', () async {
    await model().verifyKey('sk-new');

    expect(requests.single.method, 'GET');
    expect(requests.single.url.path, '/v1/models');
    expect(requests.single.headers['x-api-key'], 'sk-new');
  });

  test('lists the models of every page', () async {
    final listed = await model(
      bodies: [
        {
          'data': [
            {'id': 'claude-opus-next'},
          ],
          'has_more': true,
          'last_id': 'claude-opus-next',
        },
        {
          'data': [
            {'id': 'claude-haiku-next'},
          ],
          'has_more': false,
        },
      ],
    ).listTextModels();

    expect(listed, ['claude-opus-next', 'claude-haiku-next']);
    expect(requests.last.url.queryParameters['after_id'], 'claude-opus-next');
  });

  test('a rejected check means the model is unavailable', () {
    expect(
      model(
        status: 400,
        bodies: [error('invalid_request_error')],
      ).checkModel('claude-next'),
      throwsA(isA<ModelUnavailable>()),
    );
  });
}
