import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/data/repositories/settings_repository.dart';
import 'package:lexicon/domain/models/ai_provider.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/language_model.dart';

import '../../../testing/fakes.dart';

void main() {
  late FakePreferences preferences;
  late FakeKeyStore keyStore;
  late FakeKeyVerifier verifier;

  SettingsRepository createService() => fakeSettings(
    preferences: preferences,
    keyStore: keyStore,
    verifier: verifier,
    catalog: FakeModelCatalog(),
  );

  setUp(() {
    preferences = FakePreferences();
    keyStore = FakeKeyStore();
    verifier = FakeKeyVerifier();
  });

  test('native language defaults to Russian', () async {
    expect(await createService().nativeLanguage(), Language.ru);
  });

  test('native language persists across service instances', () async {
    await createService().setNativeLanguage(Language.en);

    expect(await createService().nativeLanguage(), Language.en);
  });

  test('uses the default model until another is chosen', () async {
    expect(await createService().modelId(), 'gemini-3.5-flash-lite');
  });

  test('chosen model persists across service instances', () async {
    await createService().setModelId('gemini-next');

    expect(await createService().modelId(), 'gemini-next');
  });

  test('saves a verified key trimmed and shows only its end', () async {
    final service = createService();

    await service.saveApiKey(' secret-1234\n');

    expect(keyStore.apiKey, 'secret-1234');
    expect(await service.maskedApiKey(), '••••1234');
  });

  test('keeps the previous key when the new one is rejected', () async {
    keyStore.apiKey = 'old-key';
    verifier.failure = const InvalidKey();

    await expectLater(
      createService().saveApiKey('bad-key'),
      throwsA(isA<InvalidKey>()),
    );

    expect(keyStore.apiKey, 'old-key');
  });

  test('removes the key', () async {
    keyStore.apiKey = 'old-key';
    final service = createService();

    await service.removeApiKey();

    expect(await service.isAiSetUp(), isFalse);
    expect(await service.maskedApiKey(), isNull);
  });

  test(
    'a key and model saved by a Gemini-only version are still used',
    () async {
      keyStore.apiKey = 'old-key';
      preferences.values['model_id'] = 'gemini-next';

      final session = await createService().session();

      expect(session?.modelId, 'gemini-next');
      expect(await createService().maskedApiKey(), '••••-key');
    },
  );

  test('has no session without a key', () async {
    expect(await createService().session(), isNull);
  });

  test('Google Gemini is active until another provider is chosen', () async {
    expect(await createService().provider(), geminiProvider);
  });

  test('the chosen provider persists across service instances', () async {
    await createService().setProvider(openAiProvider);

    expect(await createService().provider(), openAiProvider);
  });

  test('switching keeps the key and model of each provider', () async {
    keyStore.apiKey = 'gemini-key1';
    final service = createService();
    await service.setModelId('gemini-next');

    await service.setProvider(openAiProvider);
    expect(await service.maskedApiKey(), isNull);
    expect(await service.modelId(), isNull);
    await service.saveApiKey('openai-key2');
    await service.setModelId('gpt-next');
    expect((await service.session())?.modelId, 'gpt-next');

    await service.setProvider(geminiProvider);
    expect(await service.maskedApiKey(), '••••key1');
    expect((await service.session())?.modelId, 'gemini-next');
  });

  test('removing one key keeps the others', () async {
    keyStore.apiKey = 'gemini-key1';
    final service = createService();
    await service.setProvider(openAiProvider);
    await service.saveApiKey('openai-key2');

    await service.removeApiKey();

    expect(await service.maskedApiKey(), isNull);
    expect(keyStore.apiKey, 'gemini-key1');
  });

  test('has no session with a key but no model', () async {
    final service = createService();
    await service.setProvider(openAiProvider);
    await service.saveApiKey('openai-key2');

    expect(await service.session(), isNull);
  });

  test('connects the active provider with its own key only', () async {
    final connected = <String, String?>{};
    final keys = {
      geminiProvider.id: FakeKeyStore('gemini-key1'),
      openAiProvider.id: FakeKeyStore('openai-key2'),
    };
    final service = SettingsRepository(
      preferences: preferences,
      keyStores: (provider) => keys[provider.id]!,
      connect: (provider, keyStore) {
        keyStore.read().then((key) => connected[provider.id] = key);
        return FakeAiClient(
          model: FakeLanguageModel(),
          verifier: verifier,
          catalog: FakeModelCatalog(),
        );
      },
    );
    await service.setProvider(openAiProvider);
    await service.setModelId('gpt-next');

    await service.session();
    await pumpEventQueue();

    expect(connected, {'openai': 'openai-key2'});
  });
}
