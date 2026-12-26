import 'dart:async';

import '../../data/services/connectivity/connectivity_source.dart';
import 'pipeline/pipeline_worker.dart';

class ResumeTriggers {
  ResumeTriggers({
    required this._worker,
    required this._connectivity,
    required this._providerChanges,
  });

  final PipelineWorker _worker;
  final ConnectivitySource _connectivity;
  final Stream<void> _providerChanges;
  final _subscriptions = <StreamSubscription<void>>[];
  bool _wasOffline = false;

  Future<void> start() {
    _subscriptions
      ..add(_connectivity.isOnline.listen(_onConnectivity))
      ..add(_providerChanges.listen((_) => unawaited(_worker.resume())));
    return _worker.start();
  }

  Future<void> dispose() =>
      Future.wait([for (final each in _subscriptions) each.cancel()]);

  void _onConnectivity(bool isOnline) {
    if (isOnline && _wasOffline) unawaited(_worker.resume());
    _wasOffline = !isOnline;
  }
}
