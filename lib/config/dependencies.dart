import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lexicon/data/repositories/auth_repository.dart';
import 'package:lexicon/data/repositories/category_repository.dart';
import 'package:lexicon/data/repositories/context_repository.dart';
import 'package:lexicon/data/repositories/draft_repository.dart';
import 'package:lexicon/data/repositories/language_repository.dart';
import 'package:lexicon/data/repositories/pipeline_repository.dart';
import 'package:lexicon/data/repositories/practice_repository.dart';
import 'package:lexicon/data/repositories/reminder_repository.dart';
import 'package:lexicon/data/repositories/settings_repository.dart';
import 'package:lexicon/data/repositories/word_repository.dart';
import 'package:lexicon/data/services/auth/apple_client_config.dart';
import 'package:lexicon/data/services/auth/google_auth.dart';
import 'package:lexicon/data/services/auth/unsupported_auth.dart';
import 'package:lexicon/data/services/local_storage/app_database.dart';
import 'package:lexicon/data/services/connectivity/device_connectivity.dart';
import 'package:lexicon/data/services/emoji/picker_emoji_catalog.dart';
import 'package:lexicon/data/services/ai/anthropic_model.dart';
import 'package:lexicon/data/services/ai/gemini_model.dart';
import 'package:lexicon/data/services/ai/openai_compatible_model.dart';
import 'package:lexicon/data/services/notifications/local_notification_gateway.dart';
import 'package:lexicon/domain/use_cases/practice/reminders.dart';
import 'package:lexicon/data/services/local_storage/key_store.dart';
import 'package:lexicon/domain/models/ai_provider.dart';
import 'package:lexicon/domain/models/auth.dart';
import 'package:lexicon/domain/models/practice.dart';
import 'package:lexicon/domain/models/run_scope.dart';
import 'package:lexicon/domain/use_cases/conjugation/conjugation_pipeline.dart';
import 'package:lexicon/domain/use_cases/context/text_links.dart';
import 'package:lexicon/domain/use_cases/context/text_translator.dart';
import 'package:lexicon/domain/use_cases/context/translation_pipeline.dart';
import 'package:lexicon/domain/use_cases/enrichment/enrichment.dart';
import 'package:lexicon/domain/use_cases/pipeline/pipeline_worker.dart';
import 'package:lexicon/domain/use_cases/practice/cards/card_check.dart';
import 'package:lexicon/domain/use_cases/practice/practice.dart';
import 'package:lexicon/domain/use_cases/practice/gaps/gap_check.dart';
import 'package:lexicon/domain/use_cases/practice/gaps/gap_pipeline.dart';
import 'package:lexicon/domain/use_cases/practice/gaps/gap_preparation.dart';
import 'package:lexicon/domain/use_cases/practice/review/review_pipeline.dart';
import 'package:lexicon/domain/use_cases/practice/review/reviews.dart';
import 'package:lexicon/domain/use_cases/resume_triggers.dart';
import 'package:lexicon/domain/use_cases/word_queue.dart';
import 'package:lexicon/ui/lexicon_app.dart';

LexiconApp buildApp() {
  const secureStorage = FlutterSecureStorage(
    mOptions: MacOsOptions(usesDataProtectionKeychain: false),
  );
  final httpClient = http.Client();
  final settingsRepository = SettingsRepository(
    preferences: SharedPreferencesAsync(),
    keyStores: (provider) =>
        SecureKeyStore(secureStorage, providerId: provider.id),
    connect: (provider, keyStore) => switch (provider.api) {
      AiApi.gemini => GeminiModel(client: httpClient, keyStore: keyStore),
      AiApi.anthropic => AnthropicModel(
        provider: provider,
        client: httpClient,
        keyStore: keyStore,
      ),
      AiApi.openAiCompatible => OpenAiCompatibleModel(
        provider: provider,
        client: httpClient,
        keyStore: keyStore,
      ),
    },
  );
  final languageRepository = LanguageRepository(SharedPreferencesAsync());
  final database = AppDatabase.onDevice();
  final wordRepository = WordRepository(database);
  final pipelineRepository = PipelineRepository(database);
  final contextRepository = ContextRepository(database);
  final translator = TextTranslator(
    ModelRequests(settings: settingsRepository),
  );
  // Lives as long as the app, so nothing closes it.
  // ignore: close_sinks
  final duplicates = StreamController<String>.broadcast();
  final textLinks = TextLinks(
    contexts: contextRepository,
    words: wordRepository,
    pipeline: pipelineRepository,
  );
  final enrichment = enrichmentPipeline(
    settings: settingsRepository,
    words: wordRepository,
    contexts: contextRepository,
    links: textLinks,
    onDuplicate: duplicates.add,
  );
  final conjugation = conjugationPipeline(
    settings: settingsRepository,
    words: wordRepository,
  );
  final translation = translationPipeline(
    translator: translator,
    contexts: contextRepository,
  );
  final worker = PipelineWorker(
    store: pipelineRepository,
    pipelines: [enrichment, conjugation, translation],
    heldLanes: () async => {
      for (final language in await languageRepository.hidden()) language.code,
    },
    scope: RunScope.except({...reviewTypes, prepareGapsPipeline}),
  );
  final resumeTriggers = ResumeTriggers(
    worker: worker,
    connectivity: DeviceConnectivity(Connectivity()),
    providerChanges: settingsRepository.providerChanges,
    languageChanges: languageRepository.studiedChanges,
  );
  unawaited(resumeTriggers.start());
  final practiceRepository = PracticeRepository(
    database,
    SharedPreferencesAsync(),
  );
  final practice = Practice(repository: practiceRepository);
  final practiceWorker = PipelineWorker(
    store: pipelineRepository,
    pipelines: [
      reviewPipeline(
        exercise: ExerciseType.cards,
        check: CardCheckHandler(wordRepository),
        practice: practice,
      ),
      reviewPipeline(
        exercise: ExerciseType.gaps,
        check: GapCheckHandler(wordRepository),
        practice: practice,
      ),
    ],
    scope: RunScope.only(reviewTypes),
  );
  unawaited(practiceWorker.start());
  final gapPreparation = GapPreparation(
    store: pipelineRepository,
    worker: PipelineWorker(
      store: pipelineRepository,
      pipelines: [
        gapPipeline(
          requests: ModelRequests(settings: settingsRepository),
          words: wordRepository,
        ),
      ],
      scope: const RunScope.only({prepareGapsPipeline}),
    ),
  );
  unawaited(gapPreparation.discardLeftovers());
  final reminders = Reminders(
    gateway: LocalNotificationGateway(),
    repository: ReminderRepository(
      database: database,
      preferences: SharedPreferencesAsync(),
      hiddenLanguages: languageRepository.hidden,
    ),
  );
  unawaited(reminders.start());
  return LexiconApp(
    authRepository: AuthRepository(
      gateway: _authGateway(),
      preferences: SharedPreferencesAsync(),
    ),
    textTranslator: translator,
    draftRepository: DraftRepository(SharedPreferencesAsync()),
    contextRepository: contextRepository,
    practice: practice,
    reviews: Reviews(store: pipelineRepository, worker: practiceWorker),
    reminders: reminders,
    gapPreparation: gapPreparation,
    settingsRepository: settingsRepository,
    languageRepository: languageRepository,
    wordRepository: wordRepository,
    categoryRepository: CategoryRepository(database),
    emojiCatalog: PickerEmojiCatalog(),
    wordQueue: WordQueue(
      words: wordRepository,
      contexts: contextRepository,
      links: textLinks,
      pipeline: pipelineRepository,
      settings: settingsRepository,
      languages: languageRepository,
      worker: worker,
      enrichment: enrichment,
      duplicates: duplicates.stream,
    ),
  );
}

AuthGateway _authGateway() {
  if (kIsWeb) return const UnsupportedAuth();
  return switch (defaultTargetPlatform) {
    TargetPlatform.android => GoogleAuth(GoogleSignIn.instance),
    TargetPlatform.iOS => _appleAuth('IOS'),
    TargetPlatform.macOS => _appleAuth('MACOS'),
    _ => const UnsupportedAuth(),
  };
}

AuthGateway _appleAuth(String platform) => GoogleAuth(
  GoogleSignIn.instance,
  isConfigured: () => hasAppleClient(rootBundle, platform),
);
