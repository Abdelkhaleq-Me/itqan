import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Represents network connectivity status of the device.
enum NetworkConnectivityStatus { connected, disconnected, checking }

/// Manages and broadcasts network connectivity changes (WiFi, Mobile data, None).
class ConnectivityNotifier extends StateNotifier<NetworkConnectivityStatus> {
  final Connectivity _connectivity;
  StreamSubscription<List<ConnectivityResult>>? _subscription;

  ConnectivityNotifier({Connectivity? connectivity})
    : _connectivity = connectivity ?? Connectivity(),
      super(NetworkConnectivityStatus.checking) {
    _init();
  }

  Future<void> _init() async {
    try {
      final results = await _connectivity.checkConnectivity();
      if (!mounted) return;
      _updateStatus(results);
    } catch (_) {
      // Graceful fallback to avoid false offline banners if platform check fails
      if (!mounted) return;
      state = NetworkConnectivityStatus.connected;
    }

    if (!mounted) return;
    _subscription = _connectivity.onConnectivityChanged.listen((results) {
      if (!mounted) return;
      _updateStatus(results);
    });
  }

  void _updateStatus(List<ConnectivityResult> results) {
    if (!mounted) return;
    final isOffline =
        results.isEmpty ||
        (results.length == 1 && results.first == ConnectivityResult.none);

    state = isOffline
        ? NetworkConnectivityStatus.disconnected
        : NetworkConnectivityStatus.connected;
  }

  /// Manually set connectivity status (useful for unit/integration tests).
  void setStatusForTesting(NetworkConnectivityStatus status) {
    state = status;
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _subscription = null;
    super.dispose();
  }
}

/// Global provider for network connectivity status.
final connectivityProvider =
    StateNotifierProvider<ConnectivityNotifier, NetworkConnectivityStatus>((
      ref,
    ) {
      return ConnectivityNotifier();
    });

/// Convenience provider returning true if device is currently online.
final isOnlineProvider = Provider<bool>((ref) {
  final status = ref.watch(connectivityProvider);
  return status != NetworkConnectivityStatus.disconnected;
});
