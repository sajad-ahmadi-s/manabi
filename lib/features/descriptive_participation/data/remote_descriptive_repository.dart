import 'package:manabi/features/exam_participation/logic/attempt_rules.dart';

import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:manabi/core/network/api_failure.dart';
import 'package:manabi/features/descriptive_participation/logic/written_rules.dart';
import 'package:manabi/core/network/api_models.dart';
import 'package:manabi/core/network/azmoon_saz_api.dart';
import 'package:manabi/features/descriptive_participation/data/local_descriptive_repository.dart';

final class RemoteDescriptiveRepository implements DescriptiveRepository {
  RemoteDescriptiveRepository(this._api);
  final AzmoonSazApi _api;

  @override
  Future<LocalDescriptiveAttempt> read({
    required String ownerId,
    required String examId,
    String? attemptId,
  }) async {
    final a = attemptId == null
        ? await _api.startMainAttempt(examId, 'main')
        : await _api.getAttempt(attemptId);
    if (a.examId != examId || (attemptId != null && a.id != attemptId)) {
      throw const FormatException('Unexpected exam attempt');
    }
    final images = await _api.listDescriptiveImages(a.id);
    return LocalDescriptiveAttempt(
      ownerId: ownerId,
      examId: examId,
      attemptId: a.id,
      submitted: a.status == 'submitted',
      expired: a.status == 'timed_out',
      deadline: a.deadlineAt,
      serverTime: a.serverTime,
      pages: List.unmodifiable(images.items.map(_page)),
    );
  }

  LocalAnswerImage _page(ApiDescriptiveImage image) => LocalAnswerImage(
    id: image.id,
    name: image.originalName,
    mimeType: image.mediaType,
    sizeBytes: image.byteSize,
    content: '',
  );

  @override
  Future<Uint8List> readPage(
    LocalDescriptiveAttempt attempt,
    LocalAnswerImage page,
  ) async => Uint8List.fromList(
    await _api.downloadDescriptiveImage(attempt.attemptId!, page.id),
  );
  @override
  Future<Uint8List> booklet(
    LocalDescriptiveAttempt attempt, {
    String? fileId,
    String? examOwnerId,
  }) async {
    try {
      return Uint8List.fromList(
        await _api.downloadAttemptBooklet(attempt.attemptId!),
      );
    } on DioException catch (error) {
      throw switch (error.response?.statusCode) {
        401 || 403 => BookletIssue.denied,
        404 => BookletIssue.missing,
        _ => BookletIssue.unavailable,
      };
    }
  }

  @override
  Future<void> add(LocalDescriptiveAttempt attempt, AnswerUpload upload) async {
    try {
      await _api.uploadDescriptiveImage(
        attempt.attemptId!,
        MultipartFile.fromBytes(
          upload.bytes,
          filename: upload.name,
          contentType: DioMediaType.parse(upload.mediaType),
        ),
      );
    } on DioException catch (e) {
      if (ApiFailure.fromDio(e).code == 'invalid_image') {
        throw WrittenIssue.invalidImage;
      }
      rethrow;
    }
  }

  @override
  Future<void> removeImage(LocalDescriptiveAttempt attempt, String imageId) =>
      _api.deleteDescriptiveImage(attempt.attemptId!, imageId);
  @override
  Future<void> submit(LocalDescriptiveAttempt attempt) async {
    await _api.finalizeDescriptiveAttempt(attempt.attemptId!);
  }
}
