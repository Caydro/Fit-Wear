import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:injectable/injectable.dart';

/// Wraps connectivity_plus. "Has network" means a network interface is up; it
/// is a hint, not proof that the internet or our server is reachable.
abstract interface class ConnectivityService {
  bool get hasNetwork;
  Stream<bool> get onNetworkChanged;
  Future<bool> checkNow();
}

/// Asks the phone whether any network is up.
@LazySingleton(as: ConnectivityService)
class ConnectivityPlusService implements ConnectivityService {
  ConnectivityPlusService(this._connectivity) {
    _subscription = _connectivity.onConnectivityChanged.listen((results) {
      final online = _isOnline(results);
      if (online != _hasNetwork) {
        _hasNetwork = online;
        _controller.add(online);
      }
    });
  }

  final Connectivity _connectivity;
  final _controller = StreamController<bool>.broadcast();
  late final StreamSubscription<List<ConnectivityResult>> _subscription;
  bool _hasNetwork = true;

  @override
  bool get hasNetwork => _hasNetwork;

  @override
  Stream<bool> get onNetworkChanged => _controller.stream;

  @override
  Future<bool> checkNow() async {
    return _hasNetwork = _isOnline(await _connectivity.checkConnectivity());
  }

  static bool _isOnline(List<ConnectivityResult> results) =>
      results.any((result) => result != ConnectivityResult.none);

  /// Lives for the whole app; call only when tearing everything down (tests).
  Future<void> dispose() async {
    await _subscription.cancel();
    await _controller.close();
  }
}
