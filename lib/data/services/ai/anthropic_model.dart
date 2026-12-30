import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:http/http.dart' as http;

import 'package:lexicon/domain/models/ai_provider.dart';
import 'package:lexicon/domain/models/json_schema.dart';
import 'package:lexicon/domain/models/language_model.dart';
import 'package:lexicon/data/services/local_storage/key_store.dart';
import 'package:lexicon/data/services/ai/ai_transport.dart';
import 'package:lexicon/data/services/ai/response_nulls.dart';

class AnthropicModel implements AiClient {
  AnthropicModel({
    required this._provider,
    required this._client,
    required this._keyStore,
  }) : _transport = AiTransport(timeout: _provider.timeout);

  static const _apiVersion = '2026-10-21';
  static const _modelsPerPage = '1000';
  static const _outputLimit = 16000;
  static const _checkOutputLimit = 16;
  static const _enforcedSpendLimit = 'enforced_spend_limit_reached';
  static const _emptyBalanceMessage = 'credit balance is too low';
  static const _regionMessageMarkers = ['region', 'country'];

  final AiProvider _provider;
  final http.Client _client;
  final KeyStore _keyStore;
  final AiTransport _transport;

  @override
  Future<String> generateJson({
    required String modelId,
    required String systemInstruction,
    required String userMessage,
    required JsonSchema responseSchema,
  }) async {
    final response = await _createMessage({
      'model': modelId,
      'max_tokens': _outputLimit,
      'system': systemInstruction,
      'messages': [_userMessage(userMessage)],
      'output_config': {
        'format': {
          'type': 'json_schema',
          'schema': _toAnthropicSchema(responseSchema),
        },
      },
    });
    return withoutNulls(_extractText(_transport.decodeBody(response)));
  }

  @override
  Future<void> checkModel(String modelId) => _createMessage({
    'model': modelId,
    'max_tokens': _checkOutputLimit,
    'messages': [_userMessage('ping')],
  }, onBadRequest: const ModelUnavailable());

  @override
  Future<List<String>> listTextModels() async {
    final apiKey = await _savedKey();
    final modelIds = <String>[];
    String? lastId;
    do {
      final body = _transport.decodeBody(
        await _getModels(apiKey, {'after_id': ?lastId}),
      );
      if (body is! Map<String, dynamic>) throw const EmptyResponse();
      for (final model in body['data'] as List<dynamic>? ?? const []) {
        if (model case {'id': final String id} when _provider.isTextModel(id)) {
          modelIds.add(id);
        }
      }
      lastId = body['has_more'] == true ? body['last_id'] as String? : null;
    } while (lastId != null);
    return modelIds;
  }

  @override
  Future<void> verifyKey(String apiKey) => _getModels(apiKey);

  Future<String> _savedKey() async =>
      await _keyStore.read() ?? (throw const InvalidKey());

  Map<String, String> _userMessage(String content) => {
    'role': 'user',
    'content': content,
  };

  Future<http.Response> _getModels(
    String apiKey, [
    Map<String, String> query = const {},
  ]) {
    final uri = Uri.parse('${_provider.baseUrl}/models')
        .replace(queryParameters: {'limit': _modelsPerPage, ...query});
    return _send(apiKey, (headers) => _client.get(uri, headers: headers));
  }

  Future<http.Response> _createMessage(
    Map<String, dynamic> body, {
    LanguageModelException onBadRequest = const ServerError(),
  }) async => _send(
    await _savedKey(),
    (headers) => _client.post(
      Uri.parse('${_provider.baseUrl}/messages'),
      headers: {...headers, 'Content-Type': 'application/json'},
      body: jsonEncode(body),
    ),
    onBadRequest: onBadRequest,
  );

  Future<http.Response> _send(
    String apiKey,
    Future<http.Response> Function(Map<String, String> headers) request, {
    LanguageModelException onBadRequest = const ServerError(),
  }) async {
    final headers = {
      'x-api-key': _transport.checkedKey(apiKey),
      'anthropic-version': _apiVersion,
    };
    return _transport.send(
      () => request(headers),
      errorFor: (status, body) => _errorFor(status, body, onBadRequest),
    );
  }

  LanguageModelException _errorFor(
    int status,
    String body,
    LanguageModelException onBadRequest,
  ) {
    if (body.contains(_enforcedSpendLimit) ||
        body.contains(_emptyBalanceMessage)) {
      return const InvalidKey();
    }
    return switch (status) {
      HttpStatus.badRequest => onBadRequest,
      HttpStatus.forbidden when _regionMessageMarkers.any(body.contains) =>
        const RegionUnsupported(),
      HttpStatus.unauthorized ||
      HttpStatus.paymentRequired ||
      HttpStatus.forbidden => const InvalidKey(),
      HttpStatus.notFound => const ModelUnavailable(),
      HttpStatus.tooManyRequests => const RateLimited(),
      _ => const ServerError(),
    };
  }

  String _extractText(Object? body) {
    if (body case {'stop_reason': final String? stopReason}) {
      switch (stopReason) {
        case 'refusal':
          throw const Blocked();
        case 'max_tokens' || 'model_context_window_exceeded':
          throw const Truncated();
        case 'schema_enforcement_failed':
          throw const EmptyResponse();
      }
    }
    if (body case {'content': final List<dynamic> blocks}) {
      final text = [
        for (final block in blocks)
          if (block case {'type': 'text', 'text': final String text}) text,
      ].join();
      if (text.trim().isNotEmpty) return text;
    }
    throw const EmptyResponse();
  }

  Map<String, dynamic> _toAnthropicSchema(JsonSchema schema) => {
    'type': schema.type.name,
    if (schema.properties case final properties?) ...{
      'properties': properties.map(
        (name, property) => MapEntry(name, _toAnthropicSchema(property)),
      ),
      if (schema.required.isNotEmpty) 'required': schema.required,
      'additionalProperties': false,
    },
    'enum': ?schema.enumValues,
    if (schema.items case final items?) 'items': _toAnthropicSchema(items),
    if (schema.minItems case final minItems?) 'minItems': min(minItems, 1),
  };
}
