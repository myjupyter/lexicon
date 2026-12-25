import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/lexicon_app.dart';
import 'data/app_database.dart';
import 'data/gemini_model.dart';
import 'data/key_store.dart';
import 'data/word_repository.dart';
import 'services/settings_service.dart';
import 'services/word_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  const keyStore = SecureKeyStore(FlutterSecureStorage());
  final gemini = GeminiModel(client: http.Client(), keyStore: keyStore);
  final settingsService = SettingsService(
    preferences: SharedPreferencesAsync(),
    keyStore: keyStore,
    keyVerifier: gemini,
  );
  final wordService = WordService(
    model: gemini,
    modelId: GeminiModel.modelId,
    repository: WordRepository(AppDatabase.onDevice()),
    settings: settingsService,
  );
  runApp(
    LexiconApp(settingsService: settingsService, wordService: wordService),
  );
}
