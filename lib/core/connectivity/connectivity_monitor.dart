import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';

/// Reports whether the device has a network interface and, in API mode, can
/// reach the configured backend origin.
final class ConnectivityMonitor {
  ConnectivityMonitor({Connectivity? connectivity, Uri? probeUri})
    : _connectivity = connectivity ?? Connectivity(),
      _probeUri = probeUri;

  final Connectivity _connectivity;
  final Uri? _probeUri;

  Stream<bool> get statusStream =>
      _connectivity.onConnectivityChanged.asyncMap((results) async {
        if (!_hasNetwork(results)) return false;
        return _isReachable();
      }).distinct();

  Future<bool> check() async {
    final results = await _connectivity.checkConnectivity();
    if (!_hasNetwork(results)) return false;
    return _isReachable();
  }

  bool _hasNetwork(List<ConnectivityResult> results) =>
      results.any((result) => result != ConnectivityResult.none);

  Future<bool> _isReachable() async {
    final uri = _probeUri;
    if (uri == null) return true;
    try {
      await Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 3),
          receiveTimeout: const Duration(seconds: 3),
        ),
      ).getUri(uri);
      return true;
    } on DioException catch (error) {
      // A response such as 401 or 404 still proves that the server is reachable.
      return error.response != null;
    } on Object {
      return false;
    }
  }
}
