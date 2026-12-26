import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/data/repositories/context_repository.dart';
import 'package:lexicon/data/repositories/pipeline_repository.dart';
import 'package:lexicon/data/services/local_storage/app_database.dart';
import 'package:lexicon/domain/models/json_schema.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/language_model.dart';
import 'package:lexicon/domain/models/pipeline.dart';
import 'package:lexicon/domain/models/source_context.dart';
import 'package:lexicon/domain/use_cases/context/text_translator.dart';
import 'package:lexicon/domain/use_cases/context/translation_pipeline.dart';
import 'package:lexicon/domain/use_cases/enrichment/enrichment.dart';
import 'package:lexicon/domain/use_cases/pipeline/pipeline_worker.dart';

import '../../../../testing/fakes.dart';

class OfflineModel implements LanguageModel {
  bool isOnline = false;
  int requestCount = 0;

  @override
  Future<String> generateJson({
    required String modelId,
    required String systemInstruction,
    required String userMessage,
    required JsonSchema responseSchema,
  }) async {
    requestCount++;
    if (!isOnline) throw const Network();
    return jsonEncode({'translation': 'Он сдался.'});
  }
}

void main() {
  late OfflineModel model;
  late ContextRepository contexts;
  late PipelineRepository pipeline;
  late PipelineWorker worker;

  setUp(() {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    model = OfflineModel();
    contexts = ContextRepository(database);
    pipeline = PipelineRepository(database);
    worker = PipelineWorker(
      store: pipeline,
      pipelines: [
        translationPipeline(
          translator: TextTranslator(
            ModelRequests(model: model, settings: fakeSettings()),
          ),
          contexts: contexts,
        ),
      ],
    );
    addTearDown(worker.dispose);
  });

  Future<PipelineRun?> run() => pipeline.findRunForSubject(
    const Subject(contextSubjectType, 'text'),
    translatePipeline,
  );

  Future<void> queueRun() => pipeline.insertRun(
    PipelineRun(
      id: 'run',
      subject: const Subject(contextSubjectType, 'text'),
      type: translatePipeline,
      createdAt: DateTime(2026),
      lane: 'en',
    ),
    const [NewStep(translateStep)],
  );

  Future<void> save() => contexts.save(
    SourceContext(
      id: 'text',
      studiedLanguage: Language.en,
      nativeLanguage: Language.ru,
      text: 'He gave up.',
      createdAt: DateTime(2026),
    ),
  );

  test('waits offline and translates once resumed', () async {
    await save();
    await queueRun();

    await worker.wake();
    expect((await run())!.error, StepError.network);
    expect(worker.pause, StepError.network);
    expect((await contexts.find('text'))!.translation, isNull);

    model.isOnline = true;
    await worker.resume();

    expect((await contexts.find('text'))!.translation, 'Он сдался.');
    expect((await run())!.status, PipelineStatus.done);
  });

  test('drops the run of a text that is gone', () async {
    await queueRun();

    await worker.wake();

    expect(await run(), isNull);
    expect(model.requestCount, 0);
  });
}
