import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Dio LogInterceptor logs request and response details', () async {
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
            LogInterceptor(
              requestHeader: true,
              requestBody: true,
              responseHeader: true,
              responseBody: true,
              logPrint: (message) => messages.add(message.toString()),
            ),
          );

    await dio.post<Map<String, dynamic>>(
      '/v1/auth/register',
      data: const {'password': 'AzmoonSaz2026'},
    );

    expect(
      messages.any((message) => message.contains('*** Request ***')),
      isTrue,
    );
    expect(
      messages.any((message) => message.contains('AzmoonSaz2026')),
      isTrue,
    );
    expect(
      messages.any((message) => message.contains('*** Response ***')),
      isTrue,
    );
    expect(
      messages.any((message) => message.contains('response-token')),
      isTrue,
    );
  });
}
