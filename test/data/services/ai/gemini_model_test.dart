import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lexicon/data/services/ai/gemini_model.dart';
import 'package:lexicon/domain/models/json_schema.dart';
import 'package:lexicon/domain/models/language_model.dart';

import '../../../../testing/fakes.dart';

const apiKey = 'secret-key-1234';

GeminiModel modelWith(
  MockClientHandler handler, {
  Duration timeout = const Duration(seconds: 1),
}) => GeminiModel(
  client: MockClient(handler),
  keyStore: FakeKeyStore(apiKey),
  timeout: timeout,
);

GeminiModel modelReturning(int status, Object body) => modelWith(
  (_) async => http.Response.bytes(utf8.encode(jsonEncode(body)), status),
);

Map<String, dynamic> candidate(String text, {String finishReason = 'STOP'}) => {
  'candidates': [
    {
      'content': {
        'parts': [
          {'text': text},
        ],
      },
      'finishReason': finishReason,
    },
  ],
};

Map<String, dynamic> error(String message, String status, [String? reason]) => {
  'error': {
    'message': message,
    'status': status,
    'details': [
      {'reason': ?reason},
    ],
  },
};

Future<String> generate(GeminiModel model) => model.generateJson(
  modelId: 'gemini-test',
  systemInstruction: 'system',
  userMessage: 'ran',
  responseSchema: const JsonSchema.object(
    required: ['status'],
    properties: {
      'status': JsonSchema.string(enumValues: ['ok']),
      'senses': JsonSchema.array(
        items: JsonSchema.string(),
        minItems: 1,
        maxItems: 5,
      ),
    },
  ),
);

void main() {
  group('request', () {
    test('sends the designed body and keeps the key in the header', () async {
      late http.Request sent;
      final model = modelWith((request) async {
        sent = request;
        return http.Response(jsonEncode(candidate('{}')), 200);
      });

      await generate(model);

      expect(sent.method, 'POST');
      expect(
        sent.url.toString(),
        'https://generativelanguage.googleapis.com/v1beta/models/'
        'gemini-test:generateContent',
      );
      expect(sent.url.toString(), isNot(contains(apiKey)));
      expect(sent.headers['x-goog-api-key'], apiKey);
      expect(jsonDecode(sent.body), {
        'systemInstruction': {
          'parts': [
            {'text': 'system'},
          ],
        },
        'contents': [
          {
            'role': 'user',
            'parts': [
              {'text': 'ran'},
            ],
          },
        ],
        'generationConfig': {
          'temperature': 0.2,
          'maxOutputTokens': 4096,
          'responseMimeType': 'application/json',
          'responseSchema': {
            'type': 'OBJECT',
            'required': ['status'],
            'propertyOrdering': ['status', 'senses'],
            'properties': {
              'status': {
                'type': 'STRING',
                'enum': ['ok'],
              },
              'senses': {
                'type': 'ARRAY',
                'items': {'type': 'STRING'},
                'minItems': 1,
                'maxItems': 5,
              },
            },
          },
        },
      });
    });

    test('returns the generated text decoded as UTF-8', () async {
      expect(
        await generate(modelReturning(200, candidate('{"a":"бег"}'))),
        '{"a":"бег"}',
      );
    });
  });

  group('error mapping', () {
    final responses = <String, (GeminiModel, TypeMatcher<Object>)>{
      '400 API_KEY_INVALID': (
        modelReturning(
          400,
          error('API key not valid.', 'INVALID_ARGUMENT', 'API_KEY_INVALID'),
        ),
        isA<InvalidKey>(),
      ),
      '401': (
        modelReturning(401, error('Denied', 'UNAUTHENTICATED')),
        isA<InvalidKey>(),
      ),
      '403': (
        modelReturning(403, error('Denied', 'PERMISSION_DENIED')),
        isA<InvalidKey>(),
      ),
      '402': (
        modelReturning(402, error('Pay', 'PAYMENT_REQUIRED')),
        isA<InvalidKey>(),
      ),
      '404': (
        modelReturning(404, error('No model', 'NOT_FOUND')),
        isA<ModelUnavailable>(),
      ),
      'other bad request': (
        modelReturning(400, error('Bad', 'INVALID_ARGUMENT')),
        isA<ServerError>(),
      ),
      'unsupported location': (
        modelReturning(
          400,
          error(
            'User location is not supported for the API use.',
            'FAILED_PRECONDITION',
          ),
        ),
        isA<RegionUnsupported>(),
      ),
      '429': (
        modelReturning(429, error('Quota', 'RESOURCE_EXHAUSTED')),
        isA<RateLimited>(),
      ),
      '503': (
        modelReturning(503, error('Overloaded', 'UNAVAILABLE')),
        isA<ServerError>(),
      ),
      'unknown error': (
        modelReturning(418, error('Teapot', 'UNKNOWN')),
        isA<ServerError>(),
      ),
      'socket failure': (
        modelWith((_) => throw const SocketException('offline')),
        isA<Network>(),
      ),
      'timeout': (
        modelWith(
          (_) => Completer<http.Response>().future,
          timeout: const Duration(milliseconds: 1),
        ),
        isA<Network>(),
      ),
      'blocked prompt': (
        modelReturning(200, {
          'promptFeedback': {'blockReason': 'SAFETY'},
        }),
        isA<Blocked>(),
      ),
      'SAFETY finish': (
        modelReturning(200, candidate('', finishReason: 'SAFETY')),
        isA<Blocked>(),
      ),
      'MAX_TOKENS finish': (
        modelReturning(200, candidate('{"a', finishReason: 'MAX_TOKENS')),
        isA<Truncated>(),
      ),
      'no candidates': (
        modelReturning(200, <String, dynamic>{}),
        isA<EmptyResponse>(),
      ),
      'empty text': (modelReturning(200, candidate(' ')), isA<EmptyResponse>()),
    };

    responses.forEach((name, expectation) {
      final (model, matcher) = expectation;
      test(name, () => expect(generate(model), throwsA(matcher)));
    });
  });

  group('key verification', () {
    test('lists models with the key in the header', () async {
      late http.Request sent;
      final model = modelWith((request) async {
        sent = request;
        return http.Response('{}', 200);
      });

      await model.verifyKey('new-key');

      expect(sent.method, 'GET');
      expect(
        sent.url.toString(),
        'https://generativelanguage.googleapis.com/v1beta/models',
      );
      expect(sent.headers['x-goog-api-key'], 'new-key');
    });

    test('reports an invalid key', () {
      final model = modelReturning(
        400,
        error('API key not valid.', 'INVALID_ARGUMENT', 'API_KEY_INVALID'),
      );
      expect(model.verifyKey(apiKey), throwsA(isA<InvalidKey>()));
    });

    test('rejects a key that cannot be sent in a header', () {
      final model = modelReturning(200, <String, dynamic>{});
      expect(model.verifyKey('ключ'), throwsA(isA<InvalidKey>()));
    });

    test('reports an unsupported region', () {
      final model = modelReturning(
        400,
        error('User location is not supported', 'FAILED_PRECONDITION'),
      );
      expect(model.verifyKey(apiKey), throwsA(isA<RegionUnsupported>()));
    });

    test('reports being offline', () {
      final model = modelWith((_) => throw const SocketException('offline'));
      expect(model.verifyKey(apiKey), throwsA(isA<Network>()));
    });
  });

  group('model list', () {
    Map<String, dynamic> listed(
      String id, [
      List<String> methods = const ['generateContent'],
    ]) => {'name': 'models/$id', 'supportedGenerationMethods': methods};

    test('keeps only text models', () async {
      final model = modelReturning(200, {
        'models': [
          listed('gemini-3.5-flash'),
          listed('gemini-3.5-flash-image'),
          listed('gemini-3.5-flash-tts'),
          listed('gemini-3.5-native-audio'),
          listed('gemini-3.5-live'),
          listed('gemini-embedding-2', ['embedContent']),
          listed('gemini-embedding-exp'),
          listed('gemini-robotics-er'),
          listed('gemini-computer-use'),
          listed('gemini-omni'),
          listed('gemini-3.5-batch', ['batchGenerateContent']),
          listed('gemma-4'),
          listed('gemini-3.5-pro'),
        ],
      });

      expect(await model.listTextModels(), [
        'gemini-3.5-flash',
        'gemini-3.5-pro',
      ]);
    });

    test('reads every page', () async {
      final sent = <Uri>[];
      final model = modelWith((request) async {
        sent.add(request.url);
        final isFirst = !request.url.queryParameters.containsKey('pageToken');
        return http.Response(
          jsonEncode({
            'models': [listed(isFirst ? 'gemini-a' : 'gemini-b')],
            if (isFirst) 'nextPageToken': 'second',
          }),
          200,
        );
      });

      expect(await model.listTextModels(), ['gemini-a', 'gemini-b']);
      expect(sent.map((url) => url.queryParameters['pageToken']), [
        null,
        'second',
      ]);
    });

    test('reports a failed page', () {
      final model = modelReturning(503, error('Down', 'UNAVAILABLE'));
      expect(model.listTextModels(), throwsA(isA<ServerError>()));
    });
  });

  group('connection check', () {
    test('sends one small structured request to the model', () async {
      final sent = <http.Request>[];
      final model = modelWith((request) async {
        sent.add(request);
        return http.Response(jsonEncode(candidate('{}')), 200);
      });

      await model.checkModel('gemini-test');

      final request = sent.single;
      expect(request.url.path, '/v1beta/models/gemini-test:generateContent');
      expect(request.headers['x-goog-api-key'], apiKey);
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      expect(body['generationConfig'], containsPair('maxOutputTokens', 16));
      expect(body['generationConfig'], contains('responseSchema'));
    });

    test('passes a truncated reply', () {
      final model = modelReturning(
        200,
        candidate('{"re', finishReason: 'MAX_TOKENS'),
      );
      expect(model.checkModel('gemini-test'), completes);
    });

    final failures = <String, (GeminiModel, TypeMatcher<Object>)>{
      'rejected key': (
        modelReturning(403, error('Denied', 'PERMISSION_DENIED')),
        isA<InvalidKey>(),
      ),
      'no credit': (
        modelReturning(402, error('Pay', 'PAYMENT_REQUIRED')),
        isA<InvalidKey>(),
      ),
      'missing model': (
        modelReturning(404, error('No model', 'NOT_FOUND')),
        isA<ModelUnavailable>(),
      ),
      'rejected request': (
        modelReturning(400, error('Bad', 'INVALID_ARGUMENT')),
        isA<ModelUnavailable>(),
      ),
      'region': (
        modelReturning(400, error('No', 'FAILED_PRECONDITION')),
        isA<RegionUnsupported>(),
      ),
      'limit': (
        modelReturning(429, error('Quota', 'RESOURCE_EXHAUSTED')),
        isA<RateLimited>(),
      ),
      'provider': (
        modelReturning(503, error('Down', 'UNAVAILABLE')),
        isA<ServerError>(),
      ),
      'offline': (
        modelWith((_) => throw const SocketException('offline')),
        isA<Network>(),
      ),
    };

    failures.forEach((name, expectation) {
      final (model, matcher) = expectation;
      test(
        'reports $name',
        () => expect(model.checkModel('gemini-test'), throwsA(matcher)),
      );
    });
  });
}
