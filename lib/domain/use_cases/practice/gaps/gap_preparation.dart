import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import 'package:lexicon/domain/models/gap_task.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/language_level.dart';
import 'package:lexicon/domain/models/pipeline.dart';
import 'package:lexicon/domain/models/pipeline_store.dart';
import 'package:lexicon/domain/use_cases/pipeline/pipeline_worker.dart';
import 'package:lexicon/domain/use_cases/practice/gaps/gap_pipeline.dart';
import 'package:lexicon/domain/use_cases/practice/gaps/gap_prompt.dart';

@immutable
sealed class PreparationResult {
  const PreparationResult();
}

final class PreparationReady extends PreparationResult {
  const PreparationReady(this.tasks);

  final List<GapTask> tasks;
}

final class PreparationFailed extends PreparationResult {
  const PreparationFailed(this.error);

  final StepError error;
}

final class PreparationCancelled extends PreparationResult {
  const PreparationCancelled();
}

abstract interface class Preparation {
  Future<PreparationResult> get result;

  Future<void> cancel();
}

class GapPreparation {
  GapPreparation({required this._store, required this._worker});

  final PipelineStore _store;
  final PipelineWorker _worker;

  Preparation prepare(
    Language language,
    List<String> wordIds, {
    LanguageLevel? level,
  }) {
    final run = PipelineRun(
      id: const Uuid().v4(),
      subject: Subject(practiceSubjectType, language.code),
      type: prepareGapsPipeline,
      createdAt: DateTime.now(),
    );
    final inserted = _store.insertRun(
      run,
      generateSteps(wordIds, level ?? defaultGapLevel),
    );
    return _Preparation(
      result: inserted.then((_) => _complete(run.id)),
      cancel: () async {
        await inserted;
        await _store.deleteRun(run.id);
      },
    );
  }

  Future<void> discardLeftovers() async {
    for (final language in Language.studiable) {
      final run = await _store.findRunForSubject(
        Subject(practiceSubjectType, language.code),
        prepareGapsPipeline,
      );
      if (run != null) await _store.deleteRun(run.id);
    }
  }

  Future<PreparationResult> _complete(String runId) async {
    await _worker.wake();
    final run = await _store.findRun(runId);
    if (run == null) return const PreparationCancelled();
    final tasks = readyTasks(await _store.stepsOf(runId));
    await _store.deleteRun(runId);
    if (run.status != PipelineStatus.done) {
      return PreparationFailed(run.error ?? StepError.unexpected);
    }
    return tasks.isEmpty
        ? const PreparationFailed(StepError.invalidOutput)
        : PreparationReady(tasks);
  }
}

class _Preparation implements Preparation {
  const _Preparation({required this.result, required this._cancel});

  @override
  final Future<PreparationResult> result;
  final Future<void> Function() _cancel;

  @override
  Future<void> cancel() => _cancel();
}
