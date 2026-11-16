import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:itqan/core/errors/network_exceptions.dart';
import 'package:itqan/core/supabase/timeout_http_client.dart';

void main() {
  group('TimeoutHttpClient Tests', () {
    test('successful request forwards response untouched', () async {
      final mock = MockClient((request) async {
        return http.Response('{"status": "ok"}', 200);
      });

      final client = TimeoutHttpClient(
        inner: mock,
        timeout: const Duration(seconds: 2),
      );
      final response = await client.get(Uri.parse('https://example.com/api'));

      expect(response.statusCode, equals(200));
      expect(response.body, equals('{"status": "ok"}'));
    });

    test(
      'request that exceeds timeout throws ServerTimeoutException',
      () async {
        final mock = MockClient((request) async {
          await Future.delayed(const Duration(milliseconds: 100));
          return http.Response('ok', 200);
        });

        final client = TimeoutHttpClient(
          inner: mock,
          timeout: const Duration(milliseconds: 20),
        );

        expect(
          () => client.get(Uri.parse('https://example.com/slow')),
          throwsA(isA<ServerTimeoutException>()),
        );
      },
    );

    test(
      'SocketException thrown by inner client maps to NoInternetException',
      () async {
        final mock = MockClient((request) async {
          throw const SocketException('Failed host lookup');
        });

        final client = TimeoutHttpClient(inner: mock);

        expect(
          () => client.get(Uri.parse('https://example.com/no-net')),
          throwsA(isA<NoInternetException>()),
        );
      },
    );

    test(
      'TimeoutException thrown by inner client maps to ServerTimeoutException',
      () async {
        final mock = MockClient((request) async {
          throw TimeoutException('Inner request timed out');
        });

        final client = TimeoutHttpClient(inner: mock);

        expect(
          () => client.get(Uri.parse('https://example.com/timeout')),
          throwsA(isA<ServerTimeoutException>()),
        );
      },
    );

    test('ClientException containing DNS / socket error maps to NoInternetException', () async {
      final mock = MockClient((request) async {
        throw http.ClientException('Failed host lookup: itqan.supabase.co');
      });

      final client = TimeoutHttpClient(inner: mock);

      expect(
        () => client.get(Uri.parse('https://example.com/dns-fail')),
        throwsA(isA<NoInternetException>()),
      );
    });

    test('close calls inner client close', () {
      bool closed = false;
      final mock = MockClient((_) async => http.Response('', 200));
      final trackingClient = _TrackingClient(mock, () => closed = true);
      final client = TimeoutHttpClient(inner: trackingClient);

      client.close();
      expect(closed, isTrue);
    });
  });
}

class _TrackingClient extends http.BaseClient {
  final http.Client _inner;
  final VoidCallback _onClose;

  _TrackingClient(this._inner, this._onClose);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    return _inner.send(request);
  }

  @override
  void close() {
    _onClose();
    _inner.close();
  }
}
