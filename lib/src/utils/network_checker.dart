import 'package:connectivity_plus/connectivity_plus.dart';

class NetworkChecker {
  final Connectivity _connectivity = Connectivity();

  /// Check current connection status.
  Future<bool> get isConnected async {
    final result = await _connectivity.checkConnectivity();
    return _hasConnection(result);
  }

  /// Stream of connection status changes.
  Stream<bool> get onConnectivityChanged {
    return _connectivity.onConnectivityChanged.map(_hasConnection);
  }

  bool _hasConnection(List<ConnectivityResult> results) {
    // If any interface is connected (wifi, mobile, ethernet, vpn, etc), we consider it online.
    // ConnectivityResult.none implies no connection.
    return results.any((r) => r != ConnectivityResult.none);
  }
}
