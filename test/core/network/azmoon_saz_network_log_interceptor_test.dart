import 'dart:convert';
import 'dart:io';

import 'package:azmoon_saz/core/network/azmoon_saz_network_log_interceptor.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'logs complete request and response details through its development sink',
    () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      final subscription = server.listen((request) async {
        await request.drain();
        request.response
          ..statusCode = HttpStatus.ok
          ..headers.contentType = ContentType.json
          ..write(jsonEncode({'access_token': 'response-token'}));
        await request.response.close();
      });
      addTearDown(() async {
        await subscription.cancel();
        await server.close(force: true);
      });

      final messages = <String>[];
      final dio =
          Dio(
              BaseOptions(
                baseUrl: 'http://${server.address.host}:${server.port}',
              ),
            )
            ..interceptors.add(
              AzmoonSazNetworkLogInterceptor(
                logSink: (message, {error, stackTrace}) =>
                    messages.add(message),
              ),
            );

      await dio.post<Map<String, dynamic>>(
        '/v1/auth/register',
        data: const {'password': 'AzmoonSaz2026'},
      );

      expect(
        messages,
        contains(
          allOf(
            contains('REQUEST POST'),
            contains('"password":"AzmoonSaz2026"'),
          ),
        ),
      );
      expect(
        messages,
        contains(
          allOf(
            contains('RESPONSE 200 POST'),
            contains('"access_token":"response-token"'),
          ),
        ),
      );
    },
  );
}
