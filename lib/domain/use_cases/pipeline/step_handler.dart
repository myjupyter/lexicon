import '../../models/pipeline.dart';
import '../../models/retry_policy.dart';

abstract interface class StepHandler {
  Future<StepResult> execute(PipelineRun run, PipelineStep step);
  RetryPolicy retryPolicyFor(StepError error);
}
