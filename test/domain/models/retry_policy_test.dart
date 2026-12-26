import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/domain/models/retry_policy.dart';

void main() {
  List<int> delays(Backoff backoff, {Duration? maxDelay}) {
    final policy = RetryPolicy(
      backoff: backoff,
      baseDelay: const Duration(seconds: 5),
      maxDelay: maxDelay ?? const Duration(minutes: 5),
    );
    return [
      for (var attempts = 1; attempts <= 4; attempts++)
        policy.delayAfter(attempts).inSeconds,
    ];
  }

  test('grows the delay as the strategy says', () {
    expect(delays(Backoff.none), [0, 0, 0, 0]);
    expect(delays(Backoff.fixed), [5, 5, 5, 5]);
    expect(delays(Backoff.linear), [5, 10, 15, 20]);
    expect(delays(Backoff.exponential), [5, 10, 20, 40]);
  });

  test('caps the delay', () {
    const cap = Duration(seconds: 12);

    expect(delays(Backoff.linear, maxDelay: cap), [5, 10, 12, 12]);
    expect(delays(Backoff.exponential, maxDelay: cap), [5, 10, 12, 12]);
  });
}
