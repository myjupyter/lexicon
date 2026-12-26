import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/data/repositories/settings_repository.dart';
import 'package:lexicon/data/repositories/word_repository.dart';
import 'package:lexicon/data/services/connectivity/connectivity_source.dart';
import 'package:lexicon/data/services/local_storage/key_store.dart';
import 'package:lexicon/domain/models/language_model.dart';
import 'package:lexicon/domain/models/pipeline.dart';
import 'package:lexicon/domain/models/word.dart';
import 'package:lexicon/domain/use_cases/word_queue.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
  List<String> modelIds = [SettingsRepository.defaultModelId, 'gemini-next'];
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
  final values = <String, String>{};

  @override
  Future<String?> getString(String key) async => values[key];

  @override
  Future<void> setString(String key, String value) async => values[key] = value;
}

SettingsRepository fakeSettings({String? apiKey = 'secret-1234'}) =>
    SettingsRepository(
      preferences: FakePreferences(),
      keyStore: FakeKeyStore(apiKey),
      keyVerifier: FakeKeyVerifier(),
      modelCatalog: FakeModelCatalog(),
    );

class FakeWordRepository extends Fake implements WordRepository {
  FakeWordRepository([List<SavedWord> words = const []]) : words = [...words];

  final List<SavedWord> words;
  final _changes = StreamController<void>.broadcast();

  void add(SavedWord saved) {
    words.insert(0, saved);
    _changes.add(null);
  }

  void replace(SavedWord saved) {
    final index = words.indexWhere((old) => old.word.id == saved.word.id);
    words[index] = saved;
    _changes.add(null);
  }

  @override
  Stream<List<SavedWord>> watchNewestFirst() => _watch(() => [...words]);

  @override
  Stream<SavedWord?> watchWord(String id) =>
      _watch(() => words.where((saved) => saved.word.id == id).firstOrNull);

  @override
  Future<void> delete(String id) async {
    words.removeWhere((saved) => saved.word.id == id);
    _changes.add(null);
  }

  Stream<T> _watch<T>(T Function() read) => Stream.multi((controller) {
    controller.add(read());
    final subscription = _changes.stream.listen((_) => controller.add(read()));
    controller.onCancel = subscription.cancel;
  });
}

class FakeWordQueue extends Fake implements WordQueue {
  FakeWordQueue([FakeWordRepository? repository])
    : repository = repository ?? FakeWordRepository();

  final FakeWordRepository repository;
  final addedInputs = <String>[];
  final retriedIds = <String>[];
  final acceptedIds = <String>[];
  Future<AddedWord> Function(String input)? onAdd;
  Future<String> Function(String wordId)? onAccept;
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

  @override
  Future<void> retry(String wordId) async => retriedIds.add(wordId);

  @override
  Future<String> acceptSuggestion(String wordId) {
    acceptedIds.add(wordId);
    return onAccept?.call(wordId) ?? Future.value(wordId);
  }

  @override
  Future<AddedWord> add(String input) {
    addedInputs.add(input);
    return onAdd!(input);
  }

  @override
  Future<void> delete(String wordId) => repository.delete(wordId);
}

class FakeConnectivity implements ConnectivitySource {
  final changes = StreamController<bool>.broadcast();

  @override
  Stream<bool> get isOnline => changes.stream;
}
