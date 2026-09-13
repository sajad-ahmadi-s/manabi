import 'dart:convert';
import 'dart:io';

import 'package:azmoon_saz/core/network/api_client.dart';
import 'package:azmoon_saz/core/network/api_configuration.dart';
import 'package:azmoon_saz/core/network/api_credentials_store.dart';
import 'package:azmoon_saz/features/exam_creation/data/remote_exam_repository.dart';
import 'package:azmoon_saz/features/exam_creation/models/exam_creation_type.dart';
import 'package:azmoon_saz/features/exam_creation/models/exam_draft.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('creates then publishes the server-backed draft', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final receivedRequests = <Map<String, dynamic>>[];
    final subscription = server.listen((request) async {
      final body = await utf8.decoder.bind(request).join();
      receivedRequests.add({
        'method': request.method,
        'path': request.uri.path,
        'authorization': request.headers.value(HttpHeaders.authorizationHeader),
        'body': body,
      });
      switch ('${request.method} ${request.uri.path}') {
        case 'POST /v1/exams':
          await _writeJson(request, HttpStatus.created, _examJson);
          return;
        case 'POST /v1/exams/exam-1/publish':
          await _writeJson(request, HttpStatus.ok, _examJson);
          return;
        default:
          await _writeJson(request, HttpStatus.notFound, const {});
          return;
      }
    });
    addTearDown(() async {
      await subscription.cancel();
      await server.close(force: true);
    });

    final repository = RemoteExamRepository(
      ApiClient(
        configuration: ApiConfiguration.parse(
          'http://${server.address.host}:${server.port}',
        ),
        credentialsStore: _MemoryCredentialsStore(),
      ).api,
    );
    final draft = ExamDraft(
      id: 'temporary-draft',
      ownerId: 'organizer-1',
      title: 'Physics final',
      type: ExamCreationType.multipleChoice,
      questionCount: 20,
      durationMinutes: 60,
      opensAt: DateTime.utc(2030, 1, 1, 10),
      closesAt: DateTime.utc(2030, 1, 1, 12),
    );

    final saved = await repository.saveDraft(draft);
    final published = await repository.publish(saved);

    expect(saved.id, 'exam-1');
    expect(saved.isPersisted, isTrue);
    expect(published.published, isTrue);
    expect(receivedRequests, hasLength(2));
    expect(receivedRequests.first['authorization'], 'Bearer access-token');
    expect(
      jsonDecode(receivedRequests.first['body'] as String),
      containsPair('question_count', 20),
    );
  });
}

const _examJson = {
  'id': 'exam-1',
  'public_slug': 'public-slug-1234567890',
  'title': 'Physics final',
  'type': 'multiple_choice',
  'lifecycle': 'scheduled',
  'question_count': 20,
  'opens_at': '2030-01-01T10:00:00Z',
  'closes_at': '2030-01-01T12:00:00Z',
  'duration_seconds': 3600,
  'negative_mark_numerator': 0,
  'negative_mark_denominator': 1,
  'practice_enabled': false,
  'practice_attempt_limit': 0,
  'created_at': '2030-01-01T09:00:00Z',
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
  ApiCredentials? _credentials = const ApiCredentials(
    accessToken: 'access-token',
    refreshToken: 'refresh-token',
  );

  @override
  Future<void> clear() async => _credentials = null;

  @override
  Future<ApiCredentials?> read() async => _credentials;

  @override
  Future<void> write(ApiCredentials credentials) async {
    _credentials = credentials;
  }
}
