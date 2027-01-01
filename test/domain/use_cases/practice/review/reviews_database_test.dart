import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/data/repositories/pipeline_repository.dart';
import 'package:lexicon/data/repositories/practice_repository.dart';
import 'package:lexicon/data/repositories/word_repository.dart';
import 'package:lexicon/data/services/local_storage/app_database.dart';
import 'package:lexicon/domain/models/practice.dart';
import 'package:lexicon/domain/models/run_scope.dart';
import 'package:lexicon/domain/use_cases/pipeline/pipeline_worker.dart';
import 'package:lexicon/domain/use_cases/practice/cards/card_check.dart';
import 'package:lexicon/domain/use_cases/practice/practice.dart';
import 'package:lexicon/domain/use_cases/practice/review/review_pipeline.dart';
import 'package:lexicon/domain/use_cases/practice/review/reviews.dart';

import '../../../../../testing/fakes.dart';
import '../../../../../testing/sample_words.dart';

void main() {
  test('scores an answer and drops the run with its word', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final words = WordRepository(database);
    final runs = PipelineRepository(database);
    final repository = PracticeRepository(database, FakePreferences());
    final reviews = Reviews(
      store: runs,
      worker: PipelineWorker(
        store: runs,
        pipelines: [
          reviewPipeline(
            exercise: ExerciseType.cards,
            check: CardCheckHandler(words),
            practice: Practice(repository: repository),
          ),
        ],
        scope: RunScope.only(reviewTypes),
      ),
    );
    final senseId = await insertMarked(words, numberedWord(0));
    final input = CardInput(
      CardAction.revealed,
      mode: PracticeMode.portion,
      senseId: senseId,
    ).encode();

    final runId = await reviews.open('word-0', ExerciseType.cards);
    final outcome = await reviews.answer(runId, input);

    expect((outcome as ReviewScored).result, ReviewResult.revealed);
    expect(await repository.history('word-0'), hasLength(1));
    await words.delete('word-0');
    expect(await runs.findRun(runId), isNull);
  });
}
