import '../../models/pipeline.dart';
import '../../models/retry_policy.dart';
import '../pipeline/step_handler.dart';
import 'enrichment.dart';

class ChooseHandler implements StepHandler {
  const ChooseHandler();

  @override
  RetryPolicy retryPolicyFor(StepError error) => enrichmentRetryPolicy(error);

  @override
  Future<StepResult> execute(PipelineRun run, PipelineStep step) async =>
      const StepNeedsInput(StepError.ambiguous);
}
