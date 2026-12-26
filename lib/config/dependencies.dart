import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../data/repositories/settings_repository.dart';
import '../data/repositories/word_repository.dart';
import '../data/services/app_database.dart';
import '../data/services/gemini_model.dart';
import '../data/services/key_store.dart';
import '../domain/use_cases/analyze_word.dart';
import '../ui/lexicon_app.dart';

LexiconApp buildApp() {
  const keyStore = SecureKeyStore(
    FlutterSecureStorage(
      mOptions: MacOsOptions(usesDataProtectionKeychain: false),
    ),
  );
  final gemini = GeminiModel(client: http.Client(), keyStore: keyStore);
  final settingsRepository = SettingsRepository(
    preferences: SharedPreferencesAsync(),
    keyStore: keyStore,
    keyVerifier: gemini,
  );
  final wordRepository = WordRepository(AppDatabase.onDevice());
  return LexiconApp(
    settingsRepository: settingsRepository,
    wordRepository: wordRepository,
    analyzeWord: AnalyzeWord(
      model: gemini,
      modelId: GeminiModel.modelId,
      repository: wordRepository,
      settings: settingsRepository,
    ),
  );
}
