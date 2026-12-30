import 'dart:async';

import 'package:lexicon/domain/models/connectivity_source.dart';
import 'package:lexicon/domain/use_cases/pipeline/pipeline_worker.dart';

class ResumeTriggers {
  ResumeTriggers({
    required this._worker,
    required this._connectivity,
    required this._providerChanges,
    required this._languageChanges,
  });

  final PipelineWorker _worker;
  final ConnectivitySource _connectivity;
  final Stream<void> _providerChanges;
  final Stream<void> _languageChanges;
  final _subscriptions = <StreamSubscription<void>>[];
  bool _wasOffline = false;

  Future<void> start() {
    _subscriptions
      ..add(_connectivity.isOnline.listen(_onConnectivity))
      ..add(_providerChanges.listen((_) => unawaited(_worker.resume())))
      ..add(_languageChanges.listen((_) => unawaited(_worker.wake())));
    return _worker.start();
  }

  Future<void> dispose() =>
      Future.wait([for (final each in _subscriptions) each.cancel()]);

  void _onConnectivity(bool isOnline) {
    if (isOnline && _wasOffline) unawaited(_worker.resume());
    _wasOffline = !isOnline;
  }
}
