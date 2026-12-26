import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/domain/use_cases/pipeline/pipeline_worker.dart';
import 'package:lexicon/domain/use_cases/resume_triggers.dart';

import '../../../testing/fakes.dart';

class SpyWorker extends Fake implements PipelineWorker {
  var starts = 0;
  var resumes = 0;

  @override
  Future<void> start() async => starts++;

  @override
  Future<void> resume() async => resumes++;
}

void main() {
  late SpyWorker worker;
  late FakeConnectivity connectivity;
  late StreamController<void> keySaves;

  setUp(() async {
    worker = SpyWorker();
    connectivity = FakeConnectivity();
    keySaves = StreamController<void>.broadcast();
    final triggers = ResumeTriggers(
      worker: worker,
      connectivity: connectivity,
      keySaves: keySaves.stream,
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

  test('resumes when a key is saved', () async {
    keySaves.add(null);
    await pumpEventQueue();

    expect(worker.resumes, 1);
  });

  test('saving a valid key announces it', () async {
    final settings = fakeSettings(apiKey: null);
    var announced = 0;
    final subscription = settings.keySaves.listen((_) => announced++);
    addTearDown(subscription.cancel);

    await settings.saveApiKey('secret-1234');
    await pumpEventQueue();

    expect(announced, 1);
  });
}
