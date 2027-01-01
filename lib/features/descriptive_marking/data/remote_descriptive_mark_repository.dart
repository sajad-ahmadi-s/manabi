import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:manabi/core/network/api_failure.dart';

import 'package:manabi/core/network/api_models.dart';
import 'package:manabi/core/network/azmoon_saz_api.dart';
import 'package:manabi/features/descriptive_marking/data/descriptive_mark_repository.dart';
import 'package:manabi/features/descriptive_marking/models/written_submission.dart';
import 'package:manabi/features/descriptive_marking/logic/mark_rules.dart';

final class RemoteDescriptiveMarkRepository
    implements DescriptiveMarkRepository {
  RemoteDescriptiveMarkRepository(this._api);
  final AzmoonSazApi _api;
  WrittenSubmission _submission(ApiDescriptiveAttempt item) =>
      WrittenSubmission(
        id: item.id,
        name: item.studentDisplayName,
        images: List.unmodifiable(item.images.map((i) => i.id)),
        score: item.score,
        feedback: item.feedback ?? '',
      );
  @override
  Future<List<WrittenSubmission>> list({
    required String examId,
    required String organizerId,
  }) async => List.unmodifiable(
    (await _api.listDescriptiveAttempts(examId)).items.map(_submission),
  );
  @override
  Future<WrittenSubmission> mark({
    required String examId,
    required String organizerId,
    required WrittenSubmission submission,
    required WrittenMark mark,
  }) async {
    try {
      return _submission(
        await _api.markDescriptiveAttempt(
          submission.id,
          ApiDescriptiveMarkRequest(score: mark.score, feedback: mark.feedback),
        ),
      );
    } on DioException catch (error) {
      if (ApiFailure.fromDio(error).code == 'attempt_closed') {
        throw MarkIssue.closed;
      }
      rethrow;
    }
  }

  @override
  Future<Uint8List> downloadImage({
    required String attemptId,
    required String imageId,
  }) async => Uint8List.fromList(
    await _api.downloadDescriptiveImage(attemptId, imageId),
  );
}
