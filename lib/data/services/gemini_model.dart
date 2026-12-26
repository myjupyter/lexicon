import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../domain/models/json_schema.dart';
import '../../domain/models/language_model.dart';
import 'key_store.dart';

class GeminiModel implements LanguageModel, ApiKeyVerifier {
  GeminiModel({
    required this._client,
    required this._keyStore,
    this._timeout = const Duration(seconds: 45),
  });

  static const modelId = 'gemini-3.5-flash-lite';

  static final _modelsUri = Uri.https(
    'generativelanguage.googleapis.com',
    '/v1beta/models',
  );
  static final _headerSafeKey = RegExp(r'^[\x21-\x7E]+$');
  static const _safetyFinishReasons = {
    'SAFETY',
    'BLOCKLIST',
    'PROHIBITED_CONTENT',
    'SPII',
  };

  final http.Client _client;
  final KeyStore _keyStore;
  final Duration _timeout;

  @override
  Future<String> generateJson({
    required String systemInstruction,
    required String userMessage,
    required JsonSchema responseSchema,
  }) async {
    final apiKey = await _keyStore.read();
    if (apiKey == null) throw const InvalidKey();
    final response = await _send(
      apiKey,
      (headers) => _client.post(
        _modelsUri.replace(path: '${_modelsUri.path}/$modelId:generateContent'),
        headers: {...headers, 'Content-Type': 'application/json'},
        body: jsonEncode({
          'systemInstruction': {
            'parts': [
              {'text': systemInstruction},
            ],
          },
          'contents': [
            {
              'role': 'user',
              'parts': [
                {'text': userMessage},
              ],
            },
          ],
          'generationConfig': {
            'temperature': 0.2,
            'maxOutputTokens': 4096,
            'responseMimeType': 'application/json',
            'responseSchema': _toGeminiSchema(responseSchema),
          },
        }),
      ),
    );
    return _extractText(_decodeBody(response));
  }

  @override
  Future<void> verifyKey(String apiKey) =>
      _send(apiKey, (headers) => _client.get(_modelsUri, headers: headers));

  Future<http.Response> _send(
    String apiKey,
    Future<http.Response> Function(Map<String, String> headers) request,
  ) async {
    if (!_headerSafeKey.hasMatch(apiKey)) throw const InvalidKey();
    final http.Response response;
    try {
      response = await request({'x-goog-api-key': apiKey}).timeout(_timeout);
    } on TimeoutException {
      throw const Network();
    } on IOException {
      throw const Network();
    } on http.ClientException {
      throw const Network();
    }
    if (response.statusCode != HttpStatus.ok) throw _errorFor(response);
    return response;
  }

  LanguageModelException _errorFor(http.Response response) {
    final body = utf8.decode(response.bodyBytes, allowMalformed: true);
    final isRegionError =
        body.contains('User location is not supported') ||
        body.contains('FAILED_PRECONDITION');
    return switch (response.statusCode) {
      400 when body.contains('API_KEY_INVALID') => const InvalidKey(),
      400 when isRegionError => const RegionUnsupported(),
      401 || 403 => const InvalidKey(),
      429 => const RateLimited(),
      _ => const ServerError(),
    };
  }

  Object? _decodeBody(http.Response response) {
    try {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw const EmptyResponse();
    }
  }

  String _extractText(Object? body) {
    if (body case {'promptFeedback': {'blockReason': String _}}) {
      throw const Blocked();
    }
    if (body case {'candidates': [final Map<String, dynamic> candidate, ...]}) {
      final finishReason = candidate['finishReason'];
      if (_safetyFinishReasons.contains(finishReason)) throw const Blocked();
      if (finishReason == 'MAX_TOKENS') throw const Truncated();
      if (candidate case {'content': {'parts': final List<dynamic> parts}}) {
        final text = [
          for (final part in parts)
            if (part case {'text': final String text}
                when part['thought'] != true)
              text,
        ].join();
        if (text.trim().isNotEmpty) return text;
      }
    }
    throw const EmptyResponse();
  }

  Map<String, dynamic> _toGeminiSchema(JsonSchema schema) => {
    'type': schema.type.name.toUpperCase(),
    if (schema.properties case final properties?) ...{
      'properties': properties.map(
        (name, property) => MapEntry(name, _toGeminiSchema(property)),
      ),
      'propertyOrdering': properties.keys.toList(),
    },
    if (schema.required.isNotEmpty) 'required': schema.required,
    'enum': ?schema.enumValues,
    if (schema.items case final items?) 'items': _toGeminiSchema(items),
    'minItems': ?schema.minItems,
    'maxItems': ?schema.maxItems,
  };
}
