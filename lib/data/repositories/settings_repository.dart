import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/models/language.dart';
import '../../domain/models/language_model.dart';
import '../services/key_store.dart';

class SettingsRepository {
  SettingsRepository({
    required this._preferences,
    required this._keyStore,
    required this._keyVerifier,
  });

  static const studiedLanguage = Language.en;
  static const defaultModelId = 'gemini-3.5-flash-lite';
  static const _modelEntry = 'model_id';
  static const _nativeLanguageEntry = 'native_lang';
  static const _visibleKeyCharacters = 4;

  final SharedPreferencesAsync _preferences;
  final KeyStore _keyStore;
  final ApiKeyVerifier _keyVerifier;
  final _keySaves = StreamController<void>.broadcast();

  Stream<void> get keySaves => _keySaves.stream;

  Future<Language> nativeLanguage() async {
    final code = await _preferences.getString(_nativeLanguageEntry);
    return code == null ? Language.ru : Language.fromCode(code);
  }

  Future<void> setNativeLanguage(Language language) =>
      _preferences.setString(_nativeLanguageEntry, language.code);

  Future<String> modelId() async =>
      await _preferences.getString(_modelEntry) ?? defaultModelId;

  Future<void> setModelId(String modelId) =>
      _preferences.setString(_modelEntry, modelId);

  Future<bool> hasApiKey() async => await _keyStore.read() != null;

  Future<String?> maskedApiKey() async {
    final apiKey = await _keyStore.read();
    if (apiKey == null) return null;
    final isLongEnough = apiKey.length > _visibleKeyCharacters;
    final visiblePart = isLongEnough
        ? apiKey.substring(apiKey.length - _visibleKeyCharacters)
        : '';
    return '••••$visiblePart';
  }

  Future<void> saveApiKey(String apiKey) async {
    final trimmedKey = apiKey.trim();
    await _keyVerifier.verifyKey(trimmedKey);
    await _keyStore.write(trimmedKey);
    _keySaves.add(null);
  }

  Future<void> removeApiKey() => _keyStore.delete();
}
