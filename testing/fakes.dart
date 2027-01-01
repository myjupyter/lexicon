// The fakes live as long as the test that made them, so nothing closes their
// controllers.
// ignore_for_file: close_sinks

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/data/repositories/draft_repository.dart';
import 'package:lexicon/data/repositories/auth_repository.dart';
import 'package:lexicon/data/repositories/category_repository.dart';
import 'package:lexicon/data/repositories/context_repository.dart';
import 'package:lexicon/data/repositories/language_repository.dart';
import 'package:lexicon/data/repositories/practice_repository.dart';
import 'package:lexicon/data/repositories/reminder_repository.dart';
import 'package:lexicon/data/repositories/settings_repository.dart';
import 'package:lexicon/data/repositories/word_repository.dart';
import 'package:lexicon/domain/models/connectivity_source.dart';
import 'package:lexicon/data/services/local_storage/key_store.dart';
import 'package:lexicon/domain/models/notification_gateway.dart';
import 'package:lexicon/domain/use_cases/practice/reminders.dart';
import 'package:lexicon/domain/models/ai_provider.dart';
import 'package:lexicon/domain/models/auth.dart';
import 'package:lexicon/domain/models/category.dart';
import 'package:lexicon/domain/models/emoji_catalog.dart';
import 'package:lexicon/domain/models/json_schema.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/language_model.dart';
import 'package:lexicon/domain/models/pipeline.dart';
import 'package:lexicon/domain/models/practice.dart';
import 'package:lexicon/domain/models/run_scope.dart';
import 'package:lexicon/domain/models/source_context.dart';
import 'package:lexicon/domain/models/text_tokens.dart';
import 'package:lexicon/domain/models/word.dart';
import 'package:lexicon/domain/models/word_group.dart';
import 'package:lexicon/domain/models/word_cursor.dart';
import 'package:lexicon/domain/models/word_variant.dart';
import 'package:lexicon/domain/use_cases/context/text_translator.dart';
import 'package:lexicon/domain/use_cases/pipeline/pipeline_worker.dart';
import 'package:lexicon/domain/use_cases/practice/cards/card_check.dart';
import 'package:lexicon/domain/use_cases/practice/practice.dart';
import 'package:lexicon/domain/use_cases/enrichment/enrichment.dart';
import 'package:lexicon/domain/use_cases/practice/gaps/gap_check.dart';
import 'package:lexicon/domain/use_cases/practice/gaps/gap_pipeline.dart';
import 'package:lexicon/domain/use_cases/practice/gaps/gap_preparation.dart';
import 'package:lexicon/domain/use_cases/practice/review/review_pipeline.dart';
import 'package:lexicon/domain/use_cases/practice/review/reviews.dart';
import 'package:lexicon/domain/use_cases/word_queue.dart';
import 'package:lexicon/utils/search_key.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'memory_pipeline_store.dart';
import 'model_responses.dart';

const sampleAccount = AuthAccount(
  id: '1',
  email: 'ada@example.org',
  name: 'Ada Lovelace',
  photoUrl: 'https://example.org/ada.png',
);

class FakeAuthGateway implements AuthGateway {
  FakeAuthGateway({this.isSupported = true});

  @override
  final bool isSupported;

  AuthAccount account = sampleAccount;
  AuthException? failure;
  Completer<void>? signInGate;
  int signInCount = 0;
  int signOutCount = 0;

  @override
  Future<AuthAccount> signIn() async {
    signInCount++;
    await signInGate?.future;
    if (failure case final failure?) throw failure;
    return account;
  }

  @override
  Future<void> signOut() async => signOutCount++;
}

AuthRepository fakeAuthRepository({
  AuthGateway? gateway,
  SharedPreferencesAsync? preferences,
}) => AuthRepository(
  gateway: gateway ?? FakeAuthGateway(),
  preferences: preferences ?? FakePreferences(),
);

class FakeKeyStore implements KeyStore {
  FakeKeyStore([this.apiKey]);

  String? apiKey;

  @override
  Future<String?> read() async => apiKey;

  @override
  Future<void> write(String apiKey) async => this.apiKey = apiKey;

  @override
  Future<void> delete() async => apiKey = null;
}

class FakeKeyVerifier implements ApiKeyVerifier {
  LanguageModelException? failure;

  @override
  Future<void> verifyKey(String apiKey) async {
    if (failure case final failure?) throw failure;
  }
}

class FakeModelCatalog implements ModelCatalog {
  List<String> modelIds = [geminiProvider.defaultModelId!, 'gemini-next'];
  LanguageModelException? listFailure;
  LanguageModelException? checkFailure;
  Completer<void>? checkGate;
  final checkedModelIds = <String>[];

  @override
  Future<List<String>> listTextModels() async {
    if (listFailure case final failure?) throw failure;
    return modelIds;
  }

  @override
  Future<void> checkModel(String modelId) async {
    checkedModelIds.add(modelId);
    await checkGate?.future;
    if (checkFailure case final failure?) throw failure;
  }
}

class FakePreferences extends Fake implements SharedPreferencesAsync {
  final values = <String, Object>{};

  @override
  Future<String?> getString(String key) async => values[key] as String?;

  @override
  Future<List<String>?> getStringList(String key) async =>
      values[key] as List<String>?;

  @override
  Future<void> setStringList(String key, List<String> value) async =>
      values[key] = value;

  @override
  Future<void> setString(String key, String value) async => values[key] = value;

  @override
  Future<int?> getInt(String key) async => values[key] as int?;

  @override
  Future<void> setInt(String key, int value) async => values[key] = value;

  @override
  Future<void> remove(String key) async => values.remove(key);
}

DraftRepository fakeDrafts() => DraftRepository(FakePreferences());

SettingsRepository fakeSettings({
  String? apiKey = 'secret-1234',
  SharedPreferencesAsync? preferences,
  KeyStore? keyStore,
  Map<String, KeyStore>? otherKeyStores,
  ApiKeyVerifier? verifier,
  ModelCatalog? catalog,
  LanguageModel? model,
}) {
  final keyStores = <String, KeyStore>{
    geminiProvider.id: keyStore ?? FakeKeyStore(apiKey),
    ...?otherKeyStores,
  };
  final client = FakeAiClient(
    model: model ?? FakeLanguageModel(),
    verifier: verifier ?? FakeKeyVerifier(),
    catalog: catalog ?? FakeModelCatalog(),
  );
  return SettingsRepository(
    preferences: preferences ?? FakePreferences(),
    keyStores: (provider) =>
        keyStores.putIfAbsent(provider.id, FakeKeyStore.new),
    connect: (_, _) => client,
  );
}

class FakeAiClient implements AiClient {
  FakeAiClient({
    required this.model,
    required this.verifier,
    required this.catalog,
  });

  final LanguageModel model;
  final ApiKeyVerifier verifier;
  final ModelCatalog catalog;

  @override
  Future<String> generateJson({
    required String modelId,
    required String systemInstruction,
    required String userMessage,
    required JsonSchema responseSchema,
  }) => model.generateJson(
    modelId: modelId,
    systemInstruction: systemInstruction,
    userMessage: userMessage,
    responseSchema: responseSchema,
  );

  @override
  Future<void> verifyKey(String apiKey) => verifier.verifyKey(apiKey);

  @override
  Future<List<String>> listTextModels() => catalog.listTextModels();

  @override
  Future<void> checkModel(String modelId) => catalog.checkModel(modelId);
}

LanguageRepository fakeLanguages([
  List<Language> studied = const [Language.en],
]) => LanguageRepository(
  FakePreferences()
    ..values['studied_langs'] = [for (final each in studied) each.code],
);

class FakeWordRepository extends Fake implements WordRepository {
  FakeWordRepository([List<SavedWord> words = const [], this.categories])
    : words = [...words] {
    for (final saved in words.reversed) {
      _rowIds[saved.word.id] = _rowIds.length;
    }
  }

  final List<SavedWord> words;
  final FakeCategoryRepository? categories;
  final _changes = StreamController<void>.broadcast();
  final _rowIds = <String, int>{};
  final newIds = <String, String>{};

  @override
  String currentId(String id) => newIds[id] ?? id;

  void add(SavedWord saved) {
    _rowIds[saved.word.id] = _rowIds.length;
    words.insert(0, saved);
    _changes.add(null);
  }

  void replace(SavedWord saved) {
    final index = words.indexWhere((old) => old.word.id == saved.word.id);
    words[index] = saved;
    _changes.add(null);
  }

  @override
  Stream<List<SavedWord>> watchNewestFirst({
    required Language language,
    WordCursor? until,
    Set<String> categoryIds = const {},
    bool matchEvery = false,
    String query = '',
  }) => _watch(
    () => [
      for (final saved in _matching(language, categoryIds, matchEvery, query))
        if (until == null || _rowIds[saved.word.id]! >= until.rowId) saved,
    ],
  );

  @override
  Future<WordCursor?> findPageEnd({
    required Language language,
    required int pageSize,
    WordCursor? after,
    Set<String> categoryIds = const {},
    bool matchEvery = false,
    String query = '',
  }) async {
    final end = _matching(language, categoryIds, matchEvery, query)
        .where(
          (saved) => after == null || _rowIds[saved.word.id]! < after.rowId,
        )
        .skip(pageSize - 1)
        .firstOrNull;
    return end == null
        ? null
        : WordCursor(createdAt: 0, rowId: _rowIds[end.word.id]!);
  }

  @override
  Stream<int> watchCount(Language language) =>
      watchMatchingCount(language: language);

  @override
  Stream<int> watchMatchingCount({
    required Language language,
    Set<String> categoryIds = const {},
    bool matchEvery = false,
    String query = '',
  }) =>
      _watch(() => _matching(language, categoryIds, matchEvery, query).length);

  bool _isAssigned(String wordId, Set<String> categoryIds, bool matchEvery) {
    final assigned = categories?.assignments[wordId] ?? const <String>{};
    return matchEvery
        ? categoryIds.every(assigned.contains)
        : categoryIds.any(assigned.contains);
  }

  Iterable<SavedWord> _matching(
    Language language,
    Set<String> categoryIds,
    bool matchEvery,
    String query,
  ) => words.where(
    (saved) =>
        saved.word.studiedLanguage == language &&
        (categoryIds.isEmpty ||
            _isAssigned(saved.word.id, categoryIds, matchEvery)) &&
        searchKey([
          saved.word.lemma,
          saved.word.enteredWord,
          ...saved.word.translations,
        ]).contains(foldForSearch(query.trim())),
  );

  @override
  Future<List<Word>> findByLanguage(Language language) async => [
    for (final saved in words)
      if (saved.word.studiedLanguage == language) saved.word,
  ];

  @override
  Future<Word?> findWord(String id) async =>
      words.where((saved) => saved.word.id == id).firstOrNull?.word;

  @override
  Stream<SavedWord?> watchWord(String id, {String pipeline = enrichPipeline}) =>
      _watch(() => words.where((saved) => saved.word.id == id).firstOrNull);

  @override
  Future<void> delete(String id) async {
    words.removeWhere((saved) => saved.word.id == id);
    _changes.add(null);
  }

  @override
  Future<void> setLearning(
    String wordId,
    Iterable<String> senseIds, {
    required bool isLearning,
  }) async {
    final saved = words.firstWhere((each) => each.word.id == wordId);
    final senses = [
      for (final group in saved.word.groups)
        ...group.senses ?? const <WordSense>[],
    ];
    final keepsAMark = senses.any(
      (sense) => sense.isLearning && !senseIds.contains(sense.id),
    );
    if (!isLearning && !keepsAMark) return;
    replace(
      SavedWord(
        word: saved.word.copyWith(
          groups: [
            for (final group in saved.word.groups)
              if (group.senses case final senses?)
                group.withSenses([
                  for (final sense in senses)
                    senseIds.contains(sense.id)
                        ? marked(sense, isLearning: isLearning)
                        : sense,
                ])
              else
                group,
          ],
        ),
        run: saved.run,
      ),
    );
  }

  Stream<T> _watch<T>(T Function() read) => _watchValue(_changes.stream, read);
}

WordSense marked(
  WordSense sense, {
  bool isLearning = true,
  SenseProgress? progress,
}) => WordSense(
  id: sense.id,
  translations: sense.translations,
  meaning: sense.meaning,
  grammar: sense.grammar,
  examples: sense.examples,
  isLearning: isLearning,
  progress: progress ?? sense.progress,
);

Stream<T> _watchValue<T>(Stream<void> changes, T Function() read) =>
    Stream.multi((controller) {
      controller.add(read());
      final subscription = changes.listen((_) => controller.add(read()));
      controller.onCancel = subscription.cancel;
    });

class FakeCategoryRepository extends Fake implements CategoryRepository {
  FakeCategoryRepository({
    List<Category> categories = const [],
    CategoryAssignments assignments = const {},
    Map<String, Language> languages = const {},
  }) : categories = [...categories],
       languages = {...languages},
       assignments = {
         for (final MapEntry(:key, :value) in assignments.entries)
           key: {...value},
       };

  final List<Category> categories;
  final CategoryAssignments assignments;
  final Map<String, Language> languages;
  final _changes = StreamController<void>.broadcast();
  int _createdCount = 0;

  @override
  String currentId(String id) => id;

  @override
  Stream<List<Category>> watchCategories(Language language) => _watchValue(
    _changes.stream,
    () => [
      for (final category in categories)
        if (_languageOf(category.id) == language) category,
    ],
  );

  @override
  Stream<CategoryAssignments> watchAssignments() => _watchValue(
    _changes.stream,
    () => {
      for (final MapEntry(:key, :value) in assignments.entries) key: {...value},
    },
  );

  @override
  Future<Category> create({
    required Language language,
    required String name,
    String? icon,
  }) async {
    final id = 'created-${++_createdCount}';
    final category = _category(id, language, name, icon);
    languages[id] = language;
    categories.add(category);
    _changes.add(null);
    return category;
  }

  @override
  Future<Category> edit(String id, {required String name, String? icon}) async {
    final category = _category(id, _languageOf(id), name, icon);
    categories[categories.indexWhere((old) => old.id == id)] = category;
    _changes.add(null);
    return category;
  }

  @override
  Future<void> delete(String id) async {
    categories.removeWhere((category) => category.id == id);
    for (final ids in assignments.values) {
      ids.remove(id);
    }
    _changes.add(null);
  }

  @override
  Future<void> assign(String wordId, String categoryId) async {
    (assignments[wordId] ??= {}).add(categoryId);
    _changes.add(null);
  }

  @override
  Future<void> unassign(String wordId, String categoryId) async {
    assignments[wordId]?.remove(categoryId);
    _changes.add(null);
  }

  Language _languageOf(String id) => languages[id] ?? Language.en;

  Category _category(String id, Language language, String name, String? icon) {
    final key = name.trim().toLowerCase();
    if (categories.any(
      (other) =>
          other.id != id &&
          _languageOf(other.id) == language &&
          other.name.toLowerCase() == key,
    )) {
      throw const CategoryNameTaken();
    }
    return Category(
      id: id,
      name: name.trim(),
      icon: icon == null || icon.trim().isEmpty ? null : icon.trim(),
    );
  }
}

class FakeContextRepository extends Fake implements ContextRepository {
  FakeContextRepository([this.texts = const {}]);

  final Map<String, List<WordContext>> texts;

  @override
  Future<List<WordContext>> findByWord(String wordId) async =>
      texts[wordId] ?? const [];

  @override
  Stream<List<WordContext>> watchByWord(String wordId) =>
      Stream.value(texts[wordId] ?? const []);
}

class FakeTextTranslator extends Fake implements TextTranslator {
  final translatedTexts = <String>[];
  Future<TextTranslation> Function(String text) onTranslate = (_) async =>
      const Translated('Перевод текста.');

  @override
  Future<TextTranslation> translate(
    String text, {
    required Language studied,
    required Language native,
  }) {
    translatedTexts.add(text);
    return onTranslate(text);
  }
}

class FakeWordQueue extends Fake implements WordQueue {
  FakeWordQueue([FakeWordRepository? repository])
    : repository = repository ?? FakeWordRepository();

  final FakeWordRepository repository;
  final addedInputs = <String>[];
  final retriedIds = <String>[];
  final requestedConjugations = <(String, int)>[];
  final retriedConjugationIds = <String>[];
  final acceptedIds = <String>[];
  Future<AddedWord> Function(String input)? onAdd;
  Future<String> Function(String wordId)? onAccept;
  final choices = <List<WordVariant>>[];
  final addedVariants = <WordVariant>[];
  Future<ChoiceOutcome> Function(String wordId)? onChoose;
  final pauses = StreamController<StepError?>.broadcast();
  final duplicateLemmas = StreamController<String>.broadcast();
  int wakeCount = 0;
  int resumeCount = 0;

  @override
  StepError? pause;

  @override
  Stream<StepError?> get pauseChanges => pauses.stream;

  @override
  Stream<String> get duplicates => duplicateLemmas.stream;

  @override
  Future<void> wake() async => wakeCount++;

  @override
  Future<void> resume() async => resumeCount++;

  final refilled = <String>[];

  @override
  Future<void> refill(String wordId) async => refilled.add(wordId);

  @override
  Future<void> retry(String wordId) async => retriedIds.add(wordId);

  @override
  Future<void> requestConjugation(String wordId, int groupIndex) async =>
      requestedConjugations.add((wordId, groupIndex));

  @override
  Future<void> retryConjugation(String wordId) async =>
      retriedConjugationIds.add(wordId);

  @override
  Future<String> acceptSuggestion(String wordId) {
    acceptedIds.add(wordId);
    return onAccept?.call(wordId) ?? Future.value(wordId);
  }

  @override
  Future<ChoiceOutcome> choose(String wordId, List<WordVariant> selected) {
    choices.add(selected);
    return onChoose?.call(wordId) ?? Future.value(ChoiceOutcome(wordId));
  }

  SeparateVariant? separateVariant;

  @override
  Future<SeparateVariant?> addVariant(
    String wordId,
    WordVariant variant,
  ) async {
    addedVariants.add(variant);
    return separateVariant;
  }

  @override
  Future<AddedWord> add(String input) {
    addedInputs.add(input);
    return onAdd!(input);
  }

  final textSaves =
      <({String text, List<String> words, String? translation})>[];
  bool needsAiSetup = false;
  Object? textSaveFailure;
  Future<bool>? textSaveResult;

  @override
  Future<bool> addFromText({
    required Language language,
    required String text,
    required List<SelectedExpression> expressions,
    String? translation,
  }) async {
    textSaves.add((
      text: text,
      words: [for (final each in expressions) each.text],
      translation: translation,
    ));
    if (textSaveFailure case final failure?) throw failure;
    return textSaveResult ?? needsAiSetup;
  }

  @override
  Future<void> delete(String wordId) => repository.delete(wordId);
}

class FakeConnectivity implements ConnectivitySource {
  final changes = StreamController<bool>.broadcast();

  @override
  Stream<bool> get isOnline => changes.stream;
}

Practice fakePractice([
  FakePracticeRepository? repository,
  DateTime Function() now = DateTime.now,
]) => Practice(repository: repository ?? FakePracticeRepository(), now: now);

class FakePracticeRepository extends Fake implements PracticeRepository {
  FakePracticeRepository([FakeWordRepository? saved])
    : saved = saved ?? FakeWordRepository();

  final FakeWordRepository saved;
  final progress = <String, SenseProgress>{};
  final events = <ReviewEvent>[];
  final savedSettings = <(ExerciseType, Language), PracticeSettings>{};
  int? savedCheckLearnedDays;
  final savedGoals = <Language, LearningGoal>{};
  final _changes = StreamController<void>.broadcast();

  @override
  Stream<void> watchChanges() => _watchValue<void>(_changes.stream, () {});

  @override
  Future<PracticeSettings> settings(
    ExerciseType exercise,
    Language language,
  ) async =>
      savedSettings[(exercise, language)] ??
      PracticeSettings(exercise: exercise, language: language);

  @override
  Future<void> saveSettings(PracticeSettings settings) async {
    savedSettings[(settings.exercise, settings.language)] = settings;
    _changes.add(null);
  }

  @override
  Future<LearningGoal> goal(Language language) async =>
      savedGoals[language] ?? const LearningGoal();

  @override
  Future<void> saveGoal(Language language, LearningGoal goal) async {
    savedGoals[language] = goal;
    _changes.add(null);
  }

  @override
  Future<int?> checkLearnedDays() async => savedCheckLearnedDays;

  @override
  Future<void> saveCheckLearnedDays(int? days) async {
    savedCheckLearnedDays = days;
    _changes.add(null);
  }

  @override
  Future<List<PracticeWord>> words(Language language) async => [
    for (final each in saved.words.reversed)
      if (each.word.studiedLanguage == language &&
          each.isFinished &&
          _marked(each.word).isNotEmpty)
        PracticeWord(
          wordId: each.word.id,
          createdAt: each.word.createdAt,
          marked: _marked(each.word),
        ),
  ];

  @override
  Future<List<MarkedSense>> markedSenses(String wordId) async => [
    for (final each in saved.words)
      if (each.word.id == wordId) ..._marked(each.word),
  ];

  List<MarkedSense> _marked(Word word) {
    final senses = [
      for (final group in word.groups) ...group.senses ?? const <WordSense>[],
    ];
    final marked = senses.where((sense) => sense.isLearning);
    return [
      for (final sense in marked.isEmpty ? senses.take(1) : marked)
        (id: sense.id, progress: progress[sense.id]),
    ];
  }

  Set<String> _senseIdsOf(Word word) => {
    for (final group in word.groups)
      for (final sense in group.senses ?? const <WordSense>[]) sense.id,
  };

  @override
  Future<AnsweredCounts> answeredInPortion(
    ExerciseType exercise,
    Language language, {
    required DateTime from,
    required DateTime to,
  }) async {
    final wordIds = {
      for (final each in saved.words)
        if (each.word.studiedLanguage == language)
          for (final senseId in _senseIdsOf(each.word)) senseId: each.word.id,
    };
    final answered = events.where(
      (event) =>
          event.exercise == exercise &&
          event.mode == PracticeMode.portion &&
          wordIds.containsKey(event.senseId) &&
          !event.createdAt.isBefore(from) &&
          event.createdAt.isBefore(to),
    );
    return AnsweredCounts(
      words: {for (final event in answered) wordIds[event.senseId]}.length,
      checks: {
        for (final event in answered)
          if (event.isCheck) wordIds[event.senseId],
      }.length,
    );
  }

  @override
  Future<Set<String>> answeredSenses(
    ExerciseType exercise,
    Language language, {
    required DateTime from,
    required DateTime to,
  }) async {
    final senseIds = {
      for (final each in saved.words)
        if (each.word.studiedLanguage == language) ..._senseIdsOf(each.word),
    };
    return {
      for (final event in events)
        if (event.exercise == exercise &&
            (event.mode == PracticeMode.portion ||
                event.mode == PracticeMode.extra) &&
            senseIds.contains(event.senseId) &&
            !event.createdAt.isBefore(from) &&
            event.createdAt.isBefore(to))
          event.senseId,
    };
  }

  @override
  Future<List<PractisedSense>> practised(Language language) async => [
    for (final each in saved.words)
      if (each.word.studiedLanguage == language)
        for (final senseId in _senseIdsOf(each.word))
          if (progress[senseId] case final found?)
            (
              progress: found,
              isMarked: _marked(each.word).any((sense) => sense.id == senseId),
            ),
  ];

  @override
  Future<void> saveLearned(
    List<SenseProgress> changed, {
    required DateTime now,
  }) async {
    for (final each in changed) {
      progress[each.senseId] = each;
    }
    _changes.add(null);
  }

  @override
  Future<Language?> languageOf(String senseId) async => saved.words
      .where((each) => _senseIdsOf(each.word).contains(senseId))
      .firstOrNull
      ?.word
      .studiedLanguage;

  @override
  Future<SenseProgress?> progressOf(String senseId) async => progress[senseId];

  @override
  Stream<bool> watchIsPractised(String wordId) => _watchValue(
    _changes.stream,
    () => saved.words.any(
      (each) =>
          each.word.id == wordId &&
          _senseIdsOf(each.word).any(progress.containsKey),
    ),
  ).distinct();

  @override
  Future<void> update(
    String senseId,
    PracticeUpdate Function(SenseProgress? current) change,
  ) async {
    final (progress: next, :event) = change(progress[senseId]);
    if (next != null) progress[senseId] = next;
    events.add(event);
    _changes.add(null);
  }
}

class FakeReminderRepository extends Fake implements ReminderRepository {
  FakeReminderRepository([this.value = const PracticeReminder()]);

  PracticeReminder value;

  @override
  Future<PracticeReminder> reminder() async => value;

  @override
  Future<void> save(PracticeReminder reminder) async => value = reminder;
}

Reminders fakeReminders({
  FakeNotificationGateway? gateway,
  FakeReminderRepository? repository,
}) => Reminders(
  gateway: gateway ?? FakeNotificationGateway(),
  repository: repository ?? FakeReminderRepository(),
);

typedef ScheduledReminder = ({int weekday, int minutes, String payload});

class FakeNotificationGateway implements NotificationGateway {
  bool isAllowed = true;
  String? launchedBy;
  final scheduled = <int, ScheduledReminder>{};
  int permissionRequests = 0;
  final _taps = StreamController<String>.broadcast();

  void tap(String payload) => _taps.add(payload);

  @override
  bool get isSupported => true;

  @override
  Stream<String> get taps => _taps.stream;

  @override
  Future<String?> initialize() async => launchedBy;

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return isAllowed;
  }

  @override
  Future<void> cancelAll() async => scheduled.clear();

  @override
  Future<void> scheduleWeekly({
    required int id,
    required int weekday,
    required int minutes,
    required String title,
    required String body,
    required String payload,
  }) async =>
      scheduled[id] = (weekday: weekday, minutes: minutes, payload: payload);
}

Reviews fakeReviews([
  FakeWordRepository? words,
  FakePracticeRepository? practice,
  MemoryPipelineStore? store,
]) {
  final saved = words ?? FakeWordRepository();
  final runs = store ?? MemoryPipelineStore();
  return Reviews(
    store: runs,
    worker: PipelineWorker(
      store: runs,
      pipelines: [
        reviewPipeline(
          exercise: ExerciseType.cards,
          check: CardCheckHandler(saved),
          practice: fakePractice(practice),
        ),
        reviewPipeline(
          exercise: ExerciseType.gaps,
          check: GapCheckHandler(saved),
          practice: fakePractice(practice),
        ),
      ],
      scope: RunScope.only(reviewTypes),
    ),
  );
}

class FakeLanguageModel extends Fake implements LanguageModel {
  FakeLanguageModel([this.respond = gapResponse]);

  Future<String> Function(String userMessage) respond;
  final messages = <String>[];
  final instructions = <String>[];

  @override
  Future<String> generateJson({
    required String modelId,
    required String systemInstruction,
    required String userMessage,
    required JsonSchema responseSchema,
  }) {
    messages.add(userMessage);
    instructions.add(systemInstruction);
    return respond(userMessage);
  }
}

GapPreparation fakePreparation({
  FakeWordRepository? words,
  FakeLanguageModel? model,
  MemoryPipelineStore? store,
  String? apiKey = 'secret-1234',
}) {
  final runs = store ?? MemoryPipelineStore();
  return GapPreparation(
    store: runs,
    worker: PipelineWorker(
      store: runs,
      pipelines: [
        gapPipeline(
          requests: ModelRequests(
            settings: fakeSettings(apiKey: apiKey, model: model),
          ),
          words: words ?? FakeWordRepository(),
        ),
      ],
      scope: const RunScope.only({prepareGapsPipeline}),
    ),
  );
}

class FakeEmojiCatalog implements EmojiCatalog {
  FakeEmojiCatalog([List<EmojiEntry>? entries])
    : entries = entries ?? sampleEmoji();

  final List<EmojiEntry> entries;

  @override
  Future<List<EmojiEntry>> load() async => entries;
}

List<EmojiEntry> sampleEmoji() => [
  EmojiEntry('✈️', ['airplane', 'travel', 'самолет']),
  EmojiEntry('🧳', ['luggage', 'travel', 'чемодан', 'путешествие']),
  EmojiEntry('🗺️', ['map', 'world', 'карта']),
  EmojiEntry('📚', ['books', 'книги']),
  EmojiEntry('🏠', ['house', 'home', 'дом']),
  EmojiEntry('🍎', ['apple', 'fruit', 'яблоко']),
  EmojiEntry('🦖', ['dinosaur', 'динозавр']),
];

Future<String> insertMarked(WordRepository words, Word word) async {
  await words.insertWord(word);
  final saved = (await words.findWord(word.id))!;
  final senseId = saved.groups.first.senses!.first.id;
  await words.setLearning(word.id, [senseId], isLearning: true);
  return senseId;
}
