import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/data/repositories/settings_repository.dart';
import 'package:lexicon/domain/models/ai_provider.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/language_model.dart';
import 'package:lexicon/domain/models/server_address.dart';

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

  group('custom server', () {
    late FakeKeyStore customKey;
    late FakeModelCatalog catalog;
    late List<String?> reached;

    SettingsRepository service() => SettingsRepository(
      preferences: preferences,
      keyStores: (provider) =>
          provider.id == customProvider.id ? customKey : keyStore,
      connect: (provider, keys) {
        reached.add(provider.baseUrl);
        return FakeAiClient(
          model: FakeLanguageModel(),
          verifier: verifier,
          catalog: catalog,
        );
      },
    );

    setUp(() async {
      customKey = FakeKeyStore();
      catalog = FakeModelCatalog();
      reached = [];
      await service().setProvider(customProvider);
    });

    for (final address in [
      'http://localhost:11434/v1',
      'http://127.0.0.1:11434/v1',
      'http://10.0.0.5/v1',
      'http://172.20.1.1/v1',
      'http://192.168.1.20:11434/v1',
      'http://studio.local:1234/v1',
      'http://[::1]:8080/v1',
      'http://[fd00::1]/v1',
      'https://ai.example.com/v1',
    ]) {
      test('accepts $address', () async {
        await service().saveServerAddress(address);

        expect(await service().serverAddress(), address);
      });
    }

    for (final address in [
      'http://ai.example.com/v1',
      'http://8.8.8.8/v1',
      'http://172.32.0.1/v1',
      'http://192.168.1.20.example.com/v1',
      'http://[2001:db8::1]/v1',
    ]) {
      test('rejects $address without sending anything', () async {
        await expectLater(
          service().saveServerAddress(address),
          throwsA(isA<InsecureAddress>()),
        );

        expect(reached, isEmpty);
        expect(await service().serverAddress(), isNull);
      });
    }

    for (final address in [
      '192.168.1.20',
      'ftp://localhost',
      'https://',
      'https://user:secret@ai.example.com',
      'https://ai.example.com/v1?key=1',
    ]) {
      test('rejects the malformed address $address', () {
        expect(
          service().saveServerAddress(address),
          throwsA(isA<InvalidAddress>()),
        );
      });
    }

    test('does not save an address that does not answer', () async {
      catalog.listFailure = const Network();

      await expectLater(
        service().saveServerAddress('http://localhost:1/v1'),
        throwsA(isA<Network>()),
      );

      expect(await service().serverAddress(), isNull);
    });

    test('saves an address that answers with an error', () async {
      catalog.listFailure = const InvalidKey();

      await service().saveServerAddress('http://localhost:1/v1/');

      expect(await service().serverAddress(), 'http://localhost:1/v1');
    });

    test('does not save an address with an unreadable model list', () async {
      catalog.listFailure = const EmptyResponse();

      await expectLater(
        service().saveServerAddress('http://localhost:1234/api/v1'),
        throwsA(isA<IncompatibleAddress>()),
      );

      expect(await service().serverAddress(), isNull);
    });

    test('saves a key for a server without a model list', () async {
      await service().saveServerAddress('http://localhost:1/v1');
      verifier.failure = const ModelUnavailable();

      await service().saveApiKey('server-key1');

      expect(customKey.apiKey, 'server-key1');
    });

    test('a new address removes the key and model of the old one', () async {
      await service().saveServerAddress('http://localhost:1/v1');
      await service().saveApiKey('server-key1');
      await service().setModelId('llama');

      await service().saveServerAddress('http://localhost:1/v1');
      expect(customKey.apiKey, 'server-key1');
      expect(await service().modelId(), 'llama');

      await service().saveServerAddress('http://localhost:2/v1');
      expect(customKey.apiKey, isNull);
      expect(await service().modelId(), isNull);
    });

    test('needs an address and a model but no key', () async {
      await service().setModelId('llama');
      expect(await service().session(), isNull);

      await service().saveServerAddress('http://localhost:1/v1');
      await service().setModelId('llama');

      expect((await service().session())?.modelId, 'llama');
      expect(reached.last, 'http://localhost:1/v1');
    });
  });
}
