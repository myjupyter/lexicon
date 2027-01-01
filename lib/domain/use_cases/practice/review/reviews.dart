import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import 'package:lexicon/domain/models/pipeline.dart';
import 'package:lexicon/domain/models/pipeline_store.dart';
import 'package:lexicon/domain/models/practice.dart';
import 'package:lexicon/domain/models/word.dart';
import 'package:lexicon/domain/use_cases/pipeline/pipeline_worker.dart';
import 'package:lexicon/domain/use_cases/practice/review/review_pipeline.dart';

@immutable
sealed class ReviewOutcome {
  const ReviewOutcome();
}

final class ReviewScored extends ReviewOutcome {
  const ReviewScored(this.result);

  final ReviewResult result;
}

final class ReviewRejected extends ReviewOutcome {
  const ReviewRejected({this.isWrongForm = false});

  final bool isWrongForm;
}

final class ReviewLost extends ReviewOutcome {
  const ReviewLost();
}

class Reviews {
  Reviews({required this._store, required this._worker});

  final PipelineStore _store;
  final PipelineWorker _worker;

  Future<String> open(String wordId, ExerciseType exercise) async {
    final run = PipelineRun(
      id: const Uuid().v4(),
      subject: Subject(wordSubjectType, wordId),
      type: reviewType(exercise),
      createdAt: DateTime.now(),
    );
    await _store.insertRun(run, const [NewStep(answerStep)]);
    await _worker.wake();
    return run.id;
  }

  Future<ReviewOutcome> answer(String runId, String input) async {
    await _worker.provide(runId, input);
    final run = await _store.findRun(runId);
    switch (run?.status) {
      case PipelineStatus.needsInput:
        final waiting = (await _store.stepsOf(runId)).last;
        return ReviewRejected(isWrongForm: waiting.kind == changeFormStep);
      case PipelineStatus.done:
        final score = (await _store.stepsOf(runId)).last;
        return ReviewScored(readScore(score.argument!).result);
      default:
        return const ReviewLost();
    }
  }
}
