import 'dart:convert';
import 'dart:typed_data';

import 'package:manabi/core/network/azmoon_saz_api.dart';
import 'package:manabi/features/exam_participation/data/attempt_repository.dart';
import 'package:manabi/features/exam_participation/data/remote_attempt_repository.dart';
import 'package:manabi/features/exam_participation/logic/attempt_rules.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late _Adapter adapter;
  late RemoteAttemptRepository repository;
  setUp(() {
    adapter = _Adapter();
    final dio = Dio(BaseOptions(baseUrl: 'https://api.example.test'))
      ..httpClientAdapter = adapter;
    addTearDown(dio.close);
    repository = RemoteAttemptRepository(AzmoonSazApi(dio));
  });
  test(
    'read by ID preserves the server clock, revision, deadline and zero option',
    () async {
      final record = await repository.read(attemptId: 'known');
      expect(adapter.request.path, '/v1/attempts/known');
      expect(adapter.request.method, 'GET');
      expect(record!.serverTime, DateTime.utc(2030));
      expect(record.deadlineAt, DateTime.utc(2030, 1, 1, 0, 5));
      expect(record.revision, 2);
      expect(record.answers, {4: 0, 5: 3});
      adapter.legacy = true;
      expect((await repository.read(attemptId: 'known'))!.serverTime, isNull);
    },
  );
  test('participant limit is distinct from a network failure', () async {
    adapter.failure = 'participant_quota_exceeded';
    adapter.status = 409;
    await expectLater(
      repository.startOrRestore(
        ownerId: 'student',
        examId: 'exam',
        duration: const Duration(minutes: 10),
      ),
      throwsA(
        isA<ParticipantQuotaFailure>().having(
          attemptIssue,
          'issue',
          AttemptIssue.quota,
        ),
      ),
    );
  });
  for (final (code, status, issue) in [
    ('invalid_answer', 400, AttemptIssue.rejected),
    ('stale_revision', 409, AttemptIssue.stale),
    ('attempt_closed', 409, AttemptIssue.closed),
    ('unavailable', 503, AttemptIssue.remote),
  ]) {
    test('maps $code on the save route', () async {
      adapter.failure = code;
      adapter.status = status;
      await expectLater(
        repository.saveAnswer(
          attemptId: 'known',
          question: 4,
          option: 0,
          expectedRevision: 2,
        ),
        throwsA(isA<AttemptFailure>().having(attemptIssue, 'issue', issue)),
      );
      expect(adapter.request.path, '/v1/attempts/known/answers/4');
      expect(adapter.request.method, 'PUT');
      expect(adapter.request.data, {
        'selected_option': 0,
        'expected_revision': 2,
      });
    });
  }
}

final class _Adapter implements HttpClientAdapter {
  late RequestOptions request;
  String? failure;
  int status = 200;
  bool legacy = false;
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    request = options;
    final data = failure != null
        ? {
            'error': {'code': failure},
          }
        : {
            'id': 'known',
            'exam_id': 'exam',
            'status': 'in_progress',
            'deadline_at': '2030-01-01T00:05:00Z',
            if (!legacy) 'server_time': '2030-01-01T00:00:00Z',
            'answer_revision': 2,
            'answers': {'4': 0, '5': 3},
          };
    return ResponseBody.fromString(
      jsonEncode(data),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
