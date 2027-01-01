import 'dart:convert';

import 'package:manabi/core/network/api_client.dart';
import 'package:manabi/core/network/api_configuration.dart';
import 'package:manabi/core/network/api_credentials_store.dart';
import 'package:manabi/core/network/api_models.dart';
import 'package:manabi/features/authentication/data/authentication_repository.dart';
import 'package:manabi/features/authentication/data/remote_authentication_repository.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('answer request preserves zero values under the server field names', () {
    expect(
      const ApiAttemptAnswerRequest(
        selectedOption: 0,
        expectedRevision: 0,
      ).toJson(),
      {'selected_option': 0, 'expected_revision': 0},
    );
  });

  late _Transport transport;
  late ApiCredentialsStore store;
  late RemoteAuthenticationRepository repository;
  setUp(() {
    transport = _Transport();
    store = kIsWeb ? BrowserApiCredentialsStore() : _NativeStore();
    repository = RemoteAuthenticationRepository(
      ApiClient(
        configuration: ApiConfiguration.parse('https://api.example.test'),
        credentialsStore: store,
        adapter: transport,
      ),
    );
  });

  test('only browser startup tries to restore from a cookie', () async {
    final session = await repository.restoreSession();
    expect(session?.userId, kIsWeb ? 'one' : null);
    expect(transport.refreshes, kIsWeb ? 1 : 0);
    expect((await store.read())?.refreshToken, isNull);
  });

  test('login, concurrent expiry and logout use one transport', () async {
    await repository.signIn(email: 'one@example.test', password: 'fixture');
    expect((await store.read())!.refreshToken, kIsWeb ? null : 'first');
    final sessions = await Future.wait([
      repository.restoreSession(),
      repository.restoreSession(),
    ]);
    expect(sessions.map((s) => s?.sessionToken), ['renewed', 'renewed']);
    expect(transport.refreshes, 1);
    await repository.signOut();
    expect(await store.read(), isNull);
    expect(transport.requests.last.path, '/v1/auth/logout');
    for (final request in transport.requests) {
      expect(request.headers['X-Client-Type'], kIsWeb ? null : 'native');
      expect(request.extra['withCredentials'], kIsWeb ? true : null);
      if (request.path.endsWith('/refresh') ||
          request.path.endsWith('/logout')) {
        expect(request.headers['Authorization'], isNull);
        expect(
          request.data,
          kIsWeb
              ? <String, String>{}
              : {
                  'refresh_token': request.path.endsWith('/refresh')
                      ? 'first'
                      : 'second',
                },
        );
      }
    }
  });

  test(
    'unavailable refresh preserves credentials, rejection clears them',
    () async {
      await repository.signIn(email: 'one@example.test', password: 'fixture');
      transport.refreshStatus = 503;
      await expectLater(
        repository.restoreSession(),
        throwsA(isA<AuthenticationRemoteFailure>()),
      );
      expect(await store.read(), isNotNull);
      transport.refreshStatus = 401;
      await expectLater(
        repository.restoreSession(),
        throwsA(isA<SessionNotFoundFailure>()),
      );
      expect(await store.read(), isNull);
    },
  );

  test(
    'a rotated session cannot replay a request as another account',
    () async {
      await repository.signIn(email: 'one@example.test', password: 'fixture');
      transport.refreshAccountId = 'two';
      await expectLater(
        repository.restoreSession(),
        throwsA(isA<SessionNotFoundFailure>()),
      );
      expect(await store.read(), isNull);
      expect(transport.requests.last.path, '/v1/auth/refresh');
    },
  );

  test('a second 401 terminates without another refresh', () async {
    await repository.signIn(email: 'one@example.test', password: 'fixture');
    transport.rejectRenewed = true;
    await expectLater(
      repository.restoreSession().timeout(const Duration(seconds: 3)),
      throwsA(isA<SessionNotFoundFailure>()),
    );
    expect(transport.refreshes, 1);
    expect(await store.read(), isNull);
  });
}

final class _NativeStore implements ApiCredentialsStore {
  ApiCredentials? value;
  @override
  Future<ApiCredentials?> read() async => value;
  @override
  Future<void> write(ApiCredentials credentials) async {
    value = credentials;
  }

  @override
  Future<void> clear() async {
    value = null;
  }
}

final class _Transport implements HttpClientAdapter {
  static const account = {
    'id': 'one',
    'email': 'one@example.test',
    'role': 'student',
    'display_name': 'One',
  };
  final requests = <RequestOptions>[];
  String refreshAccountId = 'one';
  int refreshes = 0;
  int refreshStatus = 200;
  bool rejectRenewed = false;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final refresh = options.path.endsWith('/refresh');
    if (refresh) refreshes++;
    final authorized =
        !rejectRenewed && options.headers['Authorization'] == 'Bearer renewed';
    final status = switch (options.path) {
      '/v1/me' => authorized ? 200 : 401,
      '/v1/auth/logout' => 204,
      '/v1/auth/refresh' => refreshStatus,
      '/v1/auth/login' => 200,
      _ => 404,
    };
    final data = options.path == '/v1/me'
        ? account
        : {
            'account': refresh ? {...account, 'id': refreshAccountId} : account,
            'access_token': refresh ? 'renewed' : 'initial',
            if (!kIsWeb) 'refresh_token': refresh ? 'second' : 'first',
            'expires_at': '2030-01-01T00:00:00Z',
          };
    return ResponseBody.fromString(
      status == 204 ? '' : jsonEncode(status == 200 ? data : {}),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
