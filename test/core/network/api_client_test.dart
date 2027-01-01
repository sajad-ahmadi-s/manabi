import 'dart:convert';
import 'dart:io';

import 'package:manabi/core/network/api_client.dart';
import 'package:manabi/core/network/api_configuration.dart';
import 'package:manabi/core/network/api_credentials_store.dart';
import 'package:manabi/features/authentication/data/authentication_repository.dart';
import 'package:manabi/features/authentication/data/remote_authentication_repository.dart';
import 'package:manabi/features/authentication/models/account_role.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ApiConfiguration', () {
    test('accepts an HTTP origin for a debug build', () {
      final configuration = ApiConfiguration.parse('http://127.0.0.1:8080/');

      expect(configuration.isRemoteEnabled, isTrue);
      expect(configuration.requiredBaseUri.toString(), 'http://127.0.0.1:8080');
    });

    test('rejects an endpoint with credentials or a query', () {
      expect(
        () => ApiConfiguration.parse('https://user:pass@example.com'),
        throwsArgumentError,
      );
      expect(
        () => ApiConfiguration.parse('https://example.com?preview=true'),
        throwsArgumentError,
      );
    });
  });

  test(
    'restores an expired session through the native refresh endpoint',
    () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      final credentials = _MemoryCredentialsStore(
        const ApiCredentials(
          accessToken: 'expired-access-token',
          refreshToken: 'refresh-token-one',
        ),
      );
      final requests = <_RecordedRequest>[];
      final subscription = server.listen((request) async {
        final body = await utf8.decoder.bind(request).join();
        requests.add(
          _RecordedRequest(
            method: request.method,
            path: request.uri.path,
            authorization: request.headers.value(
              HttpHeaders.authorizationHeader,
            ),
            clientType: request.headers.value('x-client-type'),
            body: body,
          ),
        );
        switch ('${request.method} ${request.uri.path}') {
          case 'GET /v1/me':
            if (request.headers.value(HttpHeaders.authorizationHeader) ==
                'Bearer renewed-access-token') {
              await _writeJson(request, HttpStatus.ok, _accountJson);
            } else {
              await _writeJson(request, HttpStatus.unauthorized, const {
                'code': 'invalid_session',
                'message': 'Authentication is required.',
              });
            }
          case 'POST /v1/auth/refresh':
            await _writeJson(request, HttpStatus.ok, {
              'account': _accountJson,
              'access_token': 'renewed-access-token',
              'refresh_token': 'refresh-token-two',
              'expires_at': '2030-01-01T00:00:00Z',
            });
          default:
            await _writeJson(request, HttpStatus.notFound, const {});
        }
      });
      addTearDown(() async {
        await subscription.cancel();
        await server.close(force: true);
      });

      final client = ApiClient(
        configuration: ApiConfiguration.parse(
          'http://${server.address.host}:${server.port}',
        ),
        credentialsStore: credentials,
      );
      final session = await RemoteAuthenticationRepository(client)
          .restoreSession();

      expect(session, isNotNull);
      expect(session!.userId, 'account-1');
      expect(session.sessionToken, 'renewed-access-token');
      expect((await credentials.read())!.refreshToken, 'refresh-token-two');
      expect(
        requests.where((request) => request.path == '/v1/auth/refresh'),
        hasLength(1),
      );
      expect(requests[1].clientType, 'native');
      expect(jsonDecode(requests[1].body), {
        'refresh_token': 'refresh-token-one',
      });
    },
  );

  test('maps invalid registration details to a displayable failure', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final subscription = server.listen((request) async {
      await request.drain();
      await _writeJson(request, HttpStatus.badRequest, const {
        'error': {
          'code': 'invalid_request',
          'message': 'The provided account details are invalid.',
        },
      });
    });
    addTearDown(() async {
      await subscription.cancel();
      await server.close(force: true);
    });

    final repository = RemoteAuthenticationRepository(
      ApiClient(
        configuration: ApiConfiguration.parse(
          'http://${server.address.host}:${server.port}',
        ),
        credentialsStore: _MemoryCredentialsStore(null),
      ),
    );

    await expectLater(
      repository.register(
        email: 'organizer@example.com',
        password: 'short',
        role: AccountRole.organizer,
      ),
      throwsA(isA<InvalidAccountDetailsFailure>()),
    );
  });
  test(
    'account requests distinguish wrong password from expired session',
    () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      var code = 'invalid_credentials';
      final subscription = server.listen((request) async {
        await request.drain();
        await _writeJson(request, HttpStatus.unauthorized, {
          'error': {'code': code},
        });
      });
      addTearDown(() async {
        await subscription.cancel();
        await server.close(force: true);
      });
      final repository = RemoteAuthenticationRepository(
        ApiClient(
          configuration: ApiConfiguration.parse(
            'http://127.0.0.1:${server.port}',
          ),
          credentialsStore: _MemoryCredentialsStore(null),
        ),
      );
      await expectLater(
        repository.changePassword(
          currentPassword: 'wrong',
          newPassword: 'fixturePassword12',
        ),
        throwsA(isA<InvalidCredentialsFailure>()),
      );
      code = 'invalid_session';
      await expectLater(
        repository.updateProfile(displayName: 'New name'),
        throwsA(isA<SessionNotFoundFailure>()),
      );
    },
  );
}

const _accountJson = {
  'id': 'account-1',
  'email': 'organizer@example.com',
  'display_name': 'Organizer',
  'role': 'organizer',
};

Future<void> _writeJson(
  HttpRequest request,
  int statusCode,
  Map<String, Object> response,
) async {
  request.response
    ..statusCode = statusCode
    ..headers.contentType = ContentType.json
    ..write(jsonEncode(response));
  await request.response.close();
}

final class _MemoryCredentialsStore implements ApiCredentialsStore {
  _MemoryCredentialsStore(this._credentials);

  ApiCredentials? _credentials;

  @override
  Future<void> clear() async => _credentials = null;

  @override
  Future<ApiCredentials?> read() async => _credentials;

  @override
  Future<void> write(ApiCredentials credentials) async {
    _credentials = credentials;
  }
}

final class _RecordedRequest {
  const _RecordedRequest({
    required this.method,
    required this.path,
    required this.authorization,
    required this.clientType,
    required this.body,
  });

  final String method;
  final String path;
  final String? authorization;
  final String? clientType;
  final String body;
}
