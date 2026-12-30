import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'package:lexicon/domain/models/ai_provider.dart';
import 'package:lexicon/domain/models/json_schema.dart';
import 'package:lexicon/domain/models/language_model.dart';
import 'package:lexicon/data/services/local_storage/key_store.dart';
import 'package:lexicon/data/services/ai/ai_transport.dart';
import 'package:lexicon/data/services/ai/response_nulls.dart';
import 'package:lexicon/data/services/ai/strict_schema.dart';

class OpenAiCompatibleModel implements AiClient {
  OpenAiCompatibleModel({
    required this._provider,
    required this._client,
    required this._keyStore,
  }) : _transport = AiTransport(timeout: _provider.timeout);

  static const _outputLimit = 8192;
  static const _checkOutputLimit = 256;
  static const _blockedFinishReasons = {'content_filter', 'sensitive'};
  static const _truncatedFinishReasons = {
    'length',
    'model_length',
    'model_context_window_exceeded',
  };
  static const _failedFinishReasons = {
    'error',
    'network_error',
    'insufficient_system_resource',
  };
  static const _regionMarkers = [
    'unsupported_country_region_territory',
    'Country, region, or territory not supported',
  ];
  static const _balanceCodes = {
    'insufficient_quota',
    'credit_balance_exhausted',
  };
  static const _balanceCodeSuffixes = [
    '_spend_limit_exceeded',
    '_usage_limit_exceeded',
  ];
  static const _unknownModelCodes = {'model_not_found', 'invalid_model'};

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
    final response = await _complete(
      modelId: modelId,
      systemInstruction: systemInstruction,
      userMessage: userMessage,
      responseSchema: responseSchema,
      outputLimit: _outputLimit,
    );
    return withoutNulls(_extractText(_transport.decodeBody(response)));
  }

  @override
  Future<void> checkModel(String modelId) async {
    final response = await _complete(
      modelId: modelId,
      systemInstruction: 'Answer in JSON.',
      userMessage: 'ping',
      responseSchema: const JsonSchema.object(
        required: ['reply'],
        properties: {'reply': JsonSchema.string()},
      ),
      outputLimit: _checkOutputLimit,
      onBadRequest: const ModelUnavailable(),
    );
    if (_transport.decodeBody(response) case {
      'choices': [{'message': Map<String, dynamic> _}, ...],
    }) {
      return;
    }
    throw const EmptyResponse();
  }

  @override
  Future<List<String>> listTextModels() async {
    if (!_provider.listsModels) return const [];
    final body = _transport.decodeBody(await _getModels(await _savedKey()));
    final models = switch (body) {
      {'data': final List<dynamic> data} => data,
      {'object': 'list', 'data': null} => const <dynamic>[],
      final List<dynamic> data => data,
      _ => throw const EmptyResponse(),
    };
    return [
      for (final model in models)
        if (model case {'id': final String id} when _isTextModel(model, id)) id,
    ]..sort();
  }

  @override
  Future<void> verifyKey(String apiKey) => switch (_provider.keyCheckModelId) {
    final modelId? => _send(
      'POST',
      'chat/completions',
      apiKey,
      body: {
        'model': modelId,
        'messages': [
          {'role': 'user', 'content': 'ping'},
        ],
        _provider.outputLimitParameter: 1,
      },
    ),
    null => _getModels(apiKey),
  };

  bool _isTextModel(Object? model, String id) {
    if (_provider.hasCustomAddress) return true;
    if (model case {'capabilities': {'completion_chat': false}}) return false;
    if (model case {'output_modalities': final List<dynamic> outputs}
        when !outputs.contains('text')) {
      return false;
    }
    return _provider.isTextModel(id);
  }

  Future<String?> _savedKey() async {
    final apiKey = await _keyStore.read();
    if (apiKey == null && _provider.requiresKey) throw const InvalidKey();
    return apiKey;
  }

  Future<http.Response> _getModels(String? apiKey) =>
      _send('GET', 'models', apiKey);

  Future<http.Response> _complete({
    required String modelId,
    required String systemInstruction,
    required String userMessage,
    required JsonSchema responseSchema,
    required int outputLimit,
    LanguageModelException onBadRequest = const ServerError(),
  }) async {
    final apiKey = await _savedKey();
    var isRejected = false;
    Future<http.Response> post(ResponseMode mode) => _send(
      'POST',
      'chat/completions',
      apiKey,
      onBadRequest: onBadRequest,
      onStatus: (status) => isRejected =
          status == HttpStatus.badRequest ||
          status == HttpStatus.unprocessableEntity,
      body: {
        'model': modelId,
        'messages': [
          {
            'role': 'system',
            'content': _instruction(mode, systemInstruction, responseSchema),
          },
          {'role': 'user', 'content': userMessage},
        ],
        'response_format': _responseFormat(mode, responseSchema),
        _provider.outputLimitParameter: outputLimit,
        ..._provider.extraParameters,
      },
    );
    try {
      return await post(_provider.responseMode);
    } on LanguageModelException {
      if (!isRejected || !_provider.fallsBackToJsonOnly) rethrow;
      return post(ResponseMode.jsonOnly);
    }
  }

  String _instruction(
    ResponseMode mode,
    String systemInstruction,
    JsonSchema schema,
  ) => switch (mode) {
    ResponseMode.schema => systemInstruction,
    ResponseMode.jsonOnly =>
      '$systemInstruction\n\n'
          'Answer with a single JSON object that matches this JSON Schema:\n'
          '${jsonEncode(schema.toMap())}',
  };

  Map<String, dynamic> _responseFormat(ResponseMode mode, JsonSchema schema) =>
      switch (mode) {
        ResponseMode.schema => {
          'type': 'json_schema',
          'json_schema': {
            'name': 'response',
            'strict': true,
            'schema': toStrictSchema(schema),
          },
        },
        ResponseMode.jsonOnly => {'type': 'json_object'},
      };

  Future<http.Response> _send(
    String method,
    String path,
    String? apiKey, {
    Map<String, dynamic>? body,
    LanguageModelException onBadRequest = const ServerError(),
    void Function(int status)? onStatus,
  }) async {
    final request = http.Request(
      method,
      Uri.parse('${_provider.baseUrl}/$path'),
    )..followRedirects = false;
    if (apiKey != null) {
      request.headers['Authorization'] =
          'Bearer ${_transport.checkedKey(apiKey)}';
    }
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }
    return _transport.send(
      () async => http.Response.fromStream(await _client.send(request)),
      errorFor: (status, body) {
        onStatus?.call(status);
        return _errorFor(status, body, onBadRequest);
      },
    );
  }

  LanguageModelException _errorFor(
    int status,
    String body,
    LanguageModelException onBadRequest,
  ) {
    final codes = _errorCodes(body);
    bool isBalanceCode(String code) =>
        _balanceCodes.contains(code) ||
        _provider.balanceErrorCodes.contains(code) ||
        _balanceCodeSuffixes.any(code.endsWith);
    bool isUnknownModelCode(String code) =>
        _unknownModelCodes.contains(code) ||
        _provider.unknownModelErrorCodes.contains(code);
    if (_regionMarkers.any(body.contains)) return const RegionUnsupported();
    if (codes.any(isBalanceCode)) return const InvalidKey();
    if (codes.any(isUnknownModelCode)) return const ModelUnavailable();
    if (codes.any(_provider.blockedErrorCodes.contains)) return const Blocked();
    return switch (status) {
      HttpStatus.badRequest || HttpStatus.unprocessableEntity => onBadRequest,
      HttpStatus.unauthorized ||
      HttpStatus.paymentRequired ||
      HttpStatus.forbidden => const InvalidKey(),
      HttpStatus.notFound => const ModelUnavailable(),
      HttpStatus.tooManyRequests => const RateLimited(),
      _ => const ServerError(),
    };
  }

  Set<String> _errorCodes(String body) {
    final Object? decoded;
    try {
      decoded = jsonDecode(body);
    } on FormatException {
      return const {};
    }
    final error = switch (decoded) {
      {'error': final Map<String, dynamic> error} => error,
      final Map<String, dynamic> error => error,
      _ => const <String, dynamic>{},
    };
    return {
      for (final code in [error['code'], error['type']])
        if (code != null) '$code',
    };
  }

  String _extractText(Object? body) {
    if (body case {'choices': [final Map<String, dynamic> choice, ...]}) {
      final finishReason = choice['finish_reason'];
      if (_blockedFinishReasons.contains(finishReason)) throw const Blocked();
      if (_truncatedFinishReasons.contains(finishReason)) {
        throw const Truncated();
      }
      if (_failedFinishReasons.contains(finishReason)) {
        throw const ServerError();
      }
      if (choice case {'message': final Map<String, dynamic> message}) {
        if (message['refusal'] != null) throw const Blocked();
        final text = switch (message['content']) {
          final String content => content,
          final List<dynamic> parts => [
            for (final part in parts)
              if (part case {'type': 'text', 'text': final String text}) text,
          ].join(),
          _ => '',
        };
        if (text.trim().isNotEmpty) return text;
      }
    }
    throw const EmptyResponse();
  }
}
