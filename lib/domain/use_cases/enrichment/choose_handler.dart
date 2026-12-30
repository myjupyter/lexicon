import 'package:lexicon/domain/models/pipeline.dart';
import 'package:lexicon/domain/models/retry_policy.dart';
import 'package:lexicon/domain/use_cases/pipeline/step_handler.dart';
import 'package:lexicon/domain/use_cases/enrichment/enrichment.dart';

class ChooseHandler implements StepHandler {
  const ChooseHandler();

  @override
  RetryPolicy retryPolicyFor(StepError error) => enrichmentRetryPolicy(error);

  @override
  Future<StepResult> execute(PipelineRun run, PipelineStep step) async =>
      const StepNeedsInput(StepError.ambiguous);
}
