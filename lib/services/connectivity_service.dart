// services/connectivity_service.dart
import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';

/// Service responsible for monitoring internet connectivity.
///
/// Wraps the [connectivity_plus] package to provide real-time connection status
/// and one-time checks.
class ConnectivityService {
  final Connectivity _connectivity = Connectivity();
  StreamSubscription<ConnectivityResult>? _subscription;
  ConnectivityResult _currentStatus = ConnectivityResult.none;

  ConnectivityResult get currentStatus => _currentStatus;
  bool get isConnected => _currentStatus != ConnectivityResult.none;

  Stream<ConnectivityResult> get onConnectivityChanged =>
      _connectivity.onConnectivityChanged;

  /// Initializes the connectivity service.
  ///
  /// Checks the initial connection status and sets up a listener for
  /// connectivity changes to update [_currentStatus] in real-time.
  Future<void> initialize() async {
    // Get initial status
    _currentStatus = await _connectivity.checkConnectivity();

    // Listen to connectivity changes
    _subscription =
        _connectivity.onConnectivityChanged.listen((ConnectivityResult result) {
      _currentStatus = result;
    });
  }

  /// Manually checks for an active internet connection.
  ///
  /// Returns `true` if there is a connection (mobile, wifi, etc.),
  /// and `false` if the status is [ConnectivityResult.none].
  Future<bool> checkConnection() async {
    final result = await _connectivity.checkConnectivity();
    return result != ConnectivityResult.none;
  }

  /// Disposes resources used by the service.
  ///
  /// Cancels the connectivity subscription to prevent memory leaks.
  void dispose() {
    _subscription?.cancel();
  }
}
