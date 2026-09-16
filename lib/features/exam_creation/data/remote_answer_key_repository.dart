import 'package:dio/dio.dart';

import 'package:azmoon_saz/core/network/api_failure.dart';
import 'package:azmoon_saz/core/network/api_models.dart';
import 'package:azmoon_saz/core/network/azmoon_saz_api.dart';
import 'package:azmoon_saz/features/exam_creation/data/local_answer_key_repository.dart';

/// Writes answer keys to the API and mirrors confirmed writes for local preview.
final class RemoteAnswerKeyRepository implements AnswerKeyRepository {
  RemoteAnswerKeyRepository({
    required AzmoonSazApi api,
    required AnswerKeyRepository cache,
  }) : _api = api,
       _cache = cache;

  final AzmoonSazApi _api;
  final AnswerKeyRepository _cache;

  @override
  Future<void> save({
    required String ownerId,
    required String examId,
    required Map<int, int> answers,
  }) async {
    try {
      await _api.replaceAnswerKey(
        examId,
        ApiAnswerKeyRequest(
          answers: answers.map(
            (question, option) => MapEntry('$question', option),
          ),
        ),
      );
      await _cache.save(ownerId: ownerId, examId: examId, answers: answers);
    } on DioException catch (error) {
      throw _answerKeyFailure(ApiFailure.fromDio(error));
    } on AnswerKeyFailure {
      rethrow;
    } on Object {
      throw const AnswerKeyRemoteFailure();
    }
  }

  @override
  Future<Map<int, int>> read({
    required String ownerId,
    required String examId,
  }) async {
    try {
      final response = await _api.readAnswerKey(examId);
      final answers = response.answers.map(
        (question, option) => MapEntry(int.parse(question), option),
      );
      await _cache.save(ownerId: ownerId, examId: examId, answers: answers);
      return answers;
    } on DioException catch (error) {
      throw _answerKeyFailure(ApiFailure.fromDio(error));
    } on AnswerKeyFailure {
      rethrow;
    } on Object {
      throw const AnswerKeyRemoteFailure();
    }
  }

  AnswerKeyFailure _answerKeyFailure(ApiFailure failure) =>
      switch (failure.code) {
        'invalid_request' ||
        'invalid_exam' ||
        'invalid_exam_state' => const AnswerKeyRemoteFailure(),
        _ => const AnswerKeyRemoteFailure(),
      };
}
