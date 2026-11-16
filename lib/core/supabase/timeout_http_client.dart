import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:itqan/core/errors/network_exceptions.dart';

/// An [http.Client] wrapper that enforces an explicit timeout (default: 15s)
/// and translates raw socket/timeout exceptions into typed [AppException]s.
class TimeoutHttpClient extends http.BaseClient {
  final http.Client _inner;
  final Duration timeout;

  TimeoutHttpClient({
    http.Client? inner,
    this.timeout = const Duration(seconds: 15),
  }) : _inner = inner ?? http.Client();

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    try {
      return await _inner
          .send(request)
          .timeout(
            timeout,
            onTimeout: () {
              throw const ServerTimeoutException();
            },
          );
    } on AppException {
      rethrow;
    } on TimeoutException {
      throw const ServerTimeoutException();
    } on SocketException {
      throw const NoInternetException();
    } catch (e) {
      if (NetworkErrorMapper.isNetworkOrTimeout(e)) {
        final lower = e.toString().toLowerCase();
        if (lower.contains('time') || lower.contains('timeout')) {
          throw const ServerTimeoutException();
        }
        throw const NoInternetException();
      }
      rethrow;
    }
  }

  @override
  void close() {
    _inner.close();
    super.close();
  }
}
