enum AiApi { gemini, openAiCompatible, anthropic }

enum ResponseMode { schema, jsonOnly }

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
    this.hasCustomAddress = false,
    this.hasMonochromeLogo = false,
    this.fallsBackToJsonOnly = false,
    this.outputLimitParameter = 'max_tokens',
    this.responseMode = ResponseMode.schema,
    this.extraParameters = const {},
    this.listsModels = true,
    this.keyCheckModelId,
    this.balanceErrorCodes = const {},
    this.unknownModelErrorCodes = const {},
    this.blockedErrorCodes = const {},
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
  final bool hasCustomAddress;
  final bool hasMonochromeLogo;
  final bool fallsBackToJsonOnly;
  final String outputLimitParameter;
  final ResponseMode responseMode;
  final Map<String, Object> extraParameters;
  final bool listsModels;
  final String? keyCheckModelId;
  final Set<String> balanceErrorCodes;
  final Set<String> unknownModelErrorCodes;
  final Set<String> blockedErrorCodes;
  final List<String> textModelPrefixes;
  final List<String> excludedModelMarkers;
  final Duration timeout;

  AiProvider at(String address, {Duration? timeout}) => AiProvider(
    id: id,
    name: name,
    api: api,
    dataNotice: dataNotice,
    keyGuideUrl: keyGuideUrl,
    requiresKey: requiresKey,
    defaultModelId: defaultModelId,
    baseUrl: address,
    hasCustomAddress: hasCustomAddress,
    hasMonochromeLogo: hasMonochromeLogo,
    fallsBackToJsonOnly: fallsBackToJsonOnly,
    outputLimitParameter: outputLimitParameter,
    responseMode: responseMode,
    extraParameters: extraParameters,
    listsModels: listsModels,
    keyCheckModelId: keyCheckModelId,
    balanceErrorCodes: balanceErrorCodes,
    unknownModelErrorCodes: unknownModelErrorCodes,
    blockedErrorCodes: blockedErrorCodes,
    textModelPrefixes: textModelPrefixes,
    excludedModelMarkers: excludedModelMarkers,
    timeout: timeout ?? this.timeout,
  );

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
  hasMonochromeLogo: true,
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

const anthropicProvider = AiProvider(
  id: 'anthropic',
  name: 'Anthropic',
  api: AiApi.anthropic,
  dataNotice:
      'Your requests are sent to Anthropic. It does not use API data to train '
      'its models without your permission.',
  keyGuideUrl: 'https://platform.claude.com/docs/en/get-api-key',
  baseUrl: 'https://api.anthropic.com/v1',
  textModelPrefixes: ['claude-'],
);

const mistralProvider = AiProvider(
  id: 'mistral',
  name: 'Mistral',
  api: AiApi.openAiCompatible,
  dataNotice:
      'Your requests are sent to Mistral. Mistral may use them to train its '
      'models unless training is turned off for your account.',
  keyGuideUrl: 'https://console.mistral.ai',
  baseUrl: 'https://api.mistral.ai/v1',
  excludedModelMarkers: [
    'clipstral',
    'embed',
    'moderation',
    'ocr',
    'shieldstral',
    'timestral',
    'transcribe',
    'tts',
  ],
);

const deepSeekProvider = AiProvider(
  id: 'deepseek',
  name: 'DeepSeek',
  api: AiApi.openAiCompatible,
  dataNotice:
      'Your requests are sent to DeepSeek, which processes data in China and '
      'may use it to train its models.',
  keyGuideUrl: 'https://platform.deepseek.com/api_keys',
  baseUrl: 'https://api.deepseek.com',
  responseMode: ResponseMode.jsonOnly,
  extraParameters: {
    'thinking': {'type': 'disabled'},
  },
);

const glmProvider = AiProvider(
  id: 'glm',
  name: 'GLM',
  api: AiApi.openAiCompatible,
  dataNotice:
      'Your requests are sent to Z.ai and processed in Singapore. Z.ai says '
      'API data is not used for training.',
  keyGuideUrl: 'https://z.ai/manage-apikey/apikey-list',
  baseUrl: 'https://api.z.ai/api/paas/v4',
  responseMode: ResponseMode.jsonOnly,
  listsModels: false,
  keyCheckModelId: 'glm-5.3-flash',
  balanceErrorCodes: {'1113'},
  unknownModelErrorCodes: {'1211', '1311'},
  blockedErrorCodes: {'1301'},
);

const customProvider = AiProvider(
  id: 'custom',
  name: 'Custom server',
  api: AiApi.openAiCompatible,
  dataNotice:
      'Your requests are sent to your server. How they are used depends on who '
      'runs it.',
  requiresKey: false,
  hasCustomAddress: true,
  fallsBackToJsonOnly: true,
  timeout: Duration(seconds: 180),
);

const aiProviders = [
  geminiProvider,
  openAiProvider,
  anthropicProvider,
  mistralProvider,
  deepSeekProvider,
  glmProvider,
  customProvider,
];
