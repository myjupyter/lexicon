class AiProvider {
  const AiProvider({
    required this.id,
    required this.name,
    required this.dataNotice,
    this.keyGuideUrl,
    this.requiresKey = true,
    this.defaultModelId,
  });

  final String id;
  final String name;
  final String dataNotice;
  final String? keyGuideUrl;
  final bool requiresKey;
  final String? defaultModelId;
}

const geminiProvider = AiProvider(
  id: 'gemini',
  name: 'Google Gemini',
  dataNotice:
      'On the free tier, Google may use your requests to improve its models.',
  keyGuideUrl: 'https://ai.google.dev/gemini-api/docs/api-key',
  defaultModelId: 'gemini-3.5-flash-lite',
);

const aiProviders = [geminiProvider];
