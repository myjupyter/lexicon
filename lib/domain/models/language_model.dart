import 'package:lexicon/domain/models/json_schema.dart';

abstract interface class LanguageModel {
  Future<String> generateJson({
    required String modelId,
    required String systemInstruction,
    required String userMessage,
    required JsonSchema responseSchema,
  });
}

abstract interface class ApiKeyVerifier {
  Future<void> verifyKey(String apiKey);
}

abstract interface class ModelCatalog {
  Future<List<String>> listTextModels();
  Future<void> checkModel(String modelId);
}

abstract interface class AiClient
    implements LanguageModel, ApiKeyVerifier, ModelCatalog {}

class ModelSession {
  const ModelSession({required this.model, required this.modelId});

  final LanguageModel model;
  final String modelId;
}

sealed class LanguageModelException implements Exception {
  const LanguageModelException();
}

final class InvalidKey extends LanguageModelException {
  const InvalidKey();
}

final class ModelUnavailable extends LanguageModelException {
  const ModelUnavailable();
}

final class RateLimited extends LanguageModelException {
  const RateLimited();
}

final class RegionUnsupported extends LanguageModelException {
  const RegionUnsupported();
}

final class Network extends LanguageModelException {
  const Network();
}

final class Blocked extends LanguageModelException {
  const Blocked();
}

final class Truncated extends LanguageModelException {
  const Truncated();
}

final class EmptyResponse extends LanguageModelException {
  const EmptyResponse();
}

final class ServerError extends LanguageModelException {
  const ServerError();
}
