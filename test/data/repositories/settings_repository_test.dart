import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/data/repositories/settings_repository.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/language_model.dart';

import '../../../testing/fakes.dart';

void main() {
  late FakePreferences preferences;
  late FakeKeyStore keyStore;
  late FakeKeyVerifier verifier;

  SettingsRepository createService() => SettingsRepository(
    preferences: preferences,
    keyStore: keyStore,
    keyVerifier: verifier,
    modelCatalog: FakeModelCatalog(),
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

    expect(await service.hasApiKey(), isFalse);
    expect(await service.maskedApiKey(), isNull);
  });
}
