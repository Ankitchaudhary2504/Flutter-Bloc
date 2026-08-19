import 'package:connectivity_plus/connectivity_plus.dart';

/// Thin wrapper around `connectivity_plus` that reports ONE thing: whether the
/// device currently has a network interface up.
///
/// It performs no navigation and imports no widget — [ConnectivityBloc]
/// consumes [onStatusChange] and turns it into app state, and the router's
/// redirect turns that state into the no-internet screen. This is what keeps
/// `api/` UI-independent (see CLAUDE.md § A.10).
///
/// Note: "connected to an interface" is not the same as "the internet works".
/// If you need true reachability, add a lightweight HEAD request here.
class ConnectivityService {
  ConnectivityService({Connectivity? connectivity})
      : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  /// Emits `true` when the device is online, `false` when it is not.
  Stream<bool> get onStatusChange =>
      _connectivity.onConnectivityChanged.map(_isOnline);

  /// One-shot check, used for the initial state and by the retry button on
  /// the no-internet screen.
  Future<bool> checkConnection() async =>
      _isOnline(await _connectivity.checkConnectivity());

  static bool _isOnline(List<ConnectivityResult> results) =>
      results.isNotEmpty && !results.contains(ConnectivityResult.none);
}
