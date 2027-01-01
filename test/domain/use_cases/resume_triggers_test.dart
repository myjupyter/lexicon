import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/data/repositories/settings_repository.dart';
import 'package:lexicon/domain/models/ai_provider.dart';
import 'package:lexicon/domain/models/language_model.dart';
import 'package:lexicon/domain/use_cases/pipeline/pipeline_worker.dart';
import 'package:lexicon/domain/use_cases/resume_triggers.dart';

import '../../../testing/fakes.dart';

class SpyWorker extends Fake implements PipelineWorker {
  var starts = 0;
  var resumes = 0;
  var wakes = 0;

  @override
  Future<void> start() async => starts++;

  @override
  Future<void> resume() async => resumes++;

  @override
  Future<void> wake() async => wakes++;
}

void main() {
  late SpyWorker worker;
  late FakeConnectivity connectivity;
  late StreamController<void> providerChanges;
  late StreamController<void> languageChanges;

  setUp(() async {
    worker = SpyWorker();
    connectivity = FakeConnectivity();
    providerChanges = StreamController<void>.broadcast();
    languageChanges = StreamController<void>.broadcast();
    addTearDown(providerChanges.close);
    addTearDown(languageChanges.close);
    final triggers = ResumeTriggers(
      worker: worker,
      connectivity: connectivity,
      providerChanges: providerChanges.stream,
      languageChanges: languageChanges.stream,
    );
    addTearDown(triggers.dispose);
    await triggers.start();
  });

  Future<void> report(List<bool> states) async {
    states.forEach(connectivity.changes.add);
    await pumpEventQueue();
  }

  test('starts the worker', () {
    expect(worker.starts, 1);
    expect(worker.resumes, 0);
  });

  test('resumes when the network comes back', () async {
    await report([false, true]);

    expect(worker.resumes, 1);
  });

  test('ignores changes that keep the device online', () async {
    await report([true, true, true]);

    expect(worker.resumes, 0);
  });

  test('resumes when the provider setup changes', () async {
    providerChanges.add(null);
    await pumpEventQueue();

    expect(worker.resumes, 1);
  });

  test('wakes without resuming when the studied languages change', () async {
    languageChanges.add(null);
    await pumpEventQueue();

    expect(worker.wakes, 1);
    expect(worker.resumes, 0);
  });

  final announcements = <String, Future<void> Function(SettingsRepository)>{
    'saving a valid key': (settings) => settings.saveApiKey('secret-1234'),
    'choosing a model': (settings) => settings.setModelId('gemini-next'),
    'a successful check': (settings) => settings.checkConnection(),
  };

  announcements.forEach((name, change) {
    test('$name is announced', () async {
      final settings = fakeSettings();
      var announced = 0;
      final subscription = settings.providerChanges.listen((_) => announced++);
      addTearDown(subscription.cancel);

      await change(settings);
      await pumpEventQueue();

      expect(announced, 1);
    });
  });

  test('choosing a provider is announced each way', () async {
    final settings = fakeSettings();
    var announced = 0;
    final subscription = settings.providerChanges.listen((_) => announced++);
    addTearDown(subscription.cancel);

    await settings.setProvider(openAiProvider);
    await settings.setProvider(geminiProvider);
    await pumpEventQueue();

    expect(announced, 2);
  });

  test('a failed check is not announced', () async {
    final catalog = FakeModelCatalog()..checkFailure = const InvalidKey();
    final settings = fakeSettings(catalog: catalog);
    var announced = 0;
    final subscription = settings.providerChanges.listen((_) => announced++);
    addTearDown(subscription.cancel);

    await expectLater(settings.checkConnection(), throwsA(isA<InvalidKey>()));
    await pumpEventQueue();

    expect(announced, 0);
  });
}
