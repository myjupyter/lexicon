import 'package:connectivity_plus/connectivity_plus.dart';

abstract interface class ConnectivitySource {
  Stream<bool> get isOnline;
}

class DeviceConnectivity implements ConnectivitySource {
  DeviceConnectivity(this._connectivity);

  final Connectivity _connectivity;

  @override
  Stream<bool> get isOnline async* {
    yield _isOnline(await _connectivity.checkConnectivity());
    yield* _connectivity.onConnectivityChanged.map(_isOnline);
  }

  bool _isOnline(List<ConnectivityResult> results) =>
      results.any((result) => result != ConnectivityResult.none);
}
