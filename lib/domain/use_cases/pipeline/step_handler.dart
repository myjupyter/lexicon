import 'package:lexicon/domain/models/pipeline.dart';
import 'package:lexicon/domain/models/retry_policy.dart';

abstract interface class StepHandler {
  Future<StepResult> execute(PipelineRun run, PipelineStep step);
  RetryPolicy retryPolicyFor(StepError error);
}
