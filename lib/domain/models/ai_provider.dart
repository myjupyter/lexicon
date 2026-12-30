enum AiApi { gemini, openAiCompatible }

class AiProvider {
  const AiProvider({
    required this.id,
    required this.name,
    required this.api,
    required this.dataNotice,
    this.keyGuideUrl,
    this.requiresKey = true,
    this.defaultModelId,
    this.baseUrl,
    this.outputLimitParameter = 'max_tokens',
    this.textModelPrefixes = const [],
    this.excludedModelMarkers = const [],
    this.timeout = const Duration(seconds: 45),
  });

  final String id;
  final String name;
  final AiApi api;
  final String dataNotice;
  final String? keyGuideUrl;
  final bool requiresKey;
  final String? defaultModelId;
  final String? baseUrl;
  final String outputLimitParameter;
  final List<String> textModelPrefixes;
  final List<String> excludedModelMarkers;
  final Duration timeout;

  bool isTextModel(String modelId) =>
      (textModelPrefixes.isEmpty ||
          textModelPrefixes.any(modelId.startsWith)) &&
      !excludedModelMarkers.any(modelId.contains);
}

const geminiProvider = AiProvider(
  id: 'gemini',
  name: 'Google Gemini',
  api: AiApi.gemini,
  dataNotice:
      'On the free tier, Google may use your requests to improve its models.',
  keyGuideUrl: 'https://ai.google.dev/gemini-api/docs/api-key',
  defaultModelId: 'gemini-3.5-flash-lite',
);

const openAiProvider = AiProvider(
  id: 'openai',
  name: 'OpenAI',
  api: AiApi.openAiCompatible,
  dataNotice:
      'Your requests are sent to OpenAI. By default, API data is not used to '
      'train its models.',
  keyGuideUrl: 'https://platform.openai.com/settings/organization/api-keys',
  baseUrl: 'https://api.openai.com/v1',
  outputLimitParameter: 'max_completion_tokens',
  textModelPrefixes: ['gpt-', 'o1', 'o3', 'o4'],
  excludedModelMarkers: [
    'audio',
    'codex',
    'cyber',
    'embedding',
    'image',
    'instruct',
    'live',
    'moderation',
    'realtime',
    'rosalind',
    'search',
    'transcribe',
    'tts',
    'whisper',
  ],
);

const aiProviders = [geminiProvider, openAiProvider];
