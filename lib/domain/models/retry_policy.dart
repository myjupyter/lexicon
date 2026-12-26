import 'package:flutter/foundation.dart';

enum Backoff { none, fixed, linear, exponential }

@immutable
class RetryPolicy {
  const RetryPolicy({
    this.maxAttempts = 1,
    this.backoff = Backoff.none,
    this.baseDelay = Duration.zero,
    this.maxDelay = const Duration(minutes: 5),
  });

  final int maxAttempts;
  final Backoff backoff;
  final Duration baseDelay;
  final Duration maxDelay;

  Duration delayAfter(int attempts) {
    final delay = switch (backoff) {
      Backoff.none => Duration.zero,
      Backoff.fixed => baseDelay,
      Backoff.linear => baseDelay * attempts,
      Backoff.exponential => _doubled(attempts - 1),
    };
    return delay > maxDelay ? maxDelay : delay;
  }

  Duration _doubled(int times) {
    var delay = baseDelay;
    for (var done = 0; done < times && delay < maxDelay; done++) {
      delay *= 2;
    }
    return delay;
  }
}
