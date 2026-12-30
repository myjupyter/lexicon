import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'package:lexicon/domain/models/language_model.dart';

typedef ErrorReader = LanguageModelException Function(int status, String body);

class AiTransport {
  const AiTransport({required this.timeout});

  static final _headerSafeKey = RegExp(r'^[\x21-\x7E]+$');

  final Duration timeout;

  String checkedKey(String apiKey) =>
      _headerSafeKey.hasMatch(apiKey) ? apiKey : (throw const InvalidKey());

  Future<http.Response> send(
    Future<http.Response> Function() request, {
    required ErrorReader errorFor,
  }) async {
    final http.Response response;
    try {
      response = await request().timeout(timeout);
    } on TimeoutException {
      throw const Network();
    } on IOException {
      throw const Network();
    } on http.ClientException {
      throw const Network();
    }
    if (response.statusCode != HttpStatus.ok) {
      throw errorFor(
        response.statusCode,
        utf8.decode(response.bodyBytes, allowMalformed: true),
      );
    }
    return response;
  }

  Object? decodeBody(http.Response response) {
    try {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw const EmptyResponse();
    }
  }
}
