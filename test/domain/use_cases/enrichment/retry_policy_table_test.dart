import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/domain/models/pipeline.dart';
import 'package:lexicon/domain/use_cases/enrichment/enrichment.dart';

void main() {
  List<int> delays(StepError error) {
    final policy = enrichmentRetryPolicy(error);
    return [
      for (var attempts = 1; attempts < policy.maxAttempts; attempts++)
        policy.delayAfter(attempts).inSeconds,
    ];
  }

  test('each kind of failure has its own attempts and delays', () {
    expect(delays(StepError.invalidOutput), [0]);
    expect(delays(StepError.serverError), [5, 10, 20]);
    expect(delays(StepError.rateLimited), [60, 120, 180]);
    for (final error in [
      StepError.network,
      StepError.invalidKey,
      StepError.missingKey,
      StepError.regionUnsupported,
      StepError.blocked,
    ]) {
      expect(delays(error), isEmpty, reason: error.name);
    }
  });
}
