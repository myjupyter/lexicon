import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/domain/models/pipeline.dart';

void main() {
  final run = PipelineRun(
    id: 'run',
    subject: const Subject('word', 'word'),
    type: 'enrich',
    createdAt: DateTime(2026),
  );
  const step = PipelineStep(
    runId: 'run',
    position: 1,
    kind: 'group',
    argument: '0',
  );

  test('a new run and step are pending and untried', () {
    expect(run.status, PipelineStatus.pending);
    expect(step.status, PipelineStatus.pending);
    expect(step.attempts, 0);
    expect(step.nextAttemptAt, isNull);
  });

  test('a status change keeps identity and drops an old reason', () {
    final failed = run.withStatus(
      PipelineStatus.failed,
      error: StepError.blocked,
    );
    final requeued = failed.withStatus(PipelineStatus.pending);

    expect(failed.error, StepError.blocked);
    expect(requeued, run);
  });

  test('an outcome keeps the argument and the attempt count', () {
    final tried = step.withOutcome(PipelineStatus.pending, attempts: 2);
    final done = tried.withOutcome(PipelineStatus.done);

    expect(done.argument, '0');
    expect(done.attempts, 2);
  });
}
