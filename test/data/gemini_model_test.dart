import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lexicon/data/gemini_model.dart';
import 'package:lexicon/domain/json_schema.dart';

import '../support/fakes.dart';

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
        '${GeminiModel.modelId}:generateContent',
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
          'maxOutputTokens': 2048,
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
}
