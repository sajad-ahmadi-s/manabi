import 'package:dio/dio.dart';
import 'dart:typed_data';

import 'package:azmoon_saz/core/network/api_failure.dart';
import 'package:azmoon_saz/core/network/api_models.dart';
import 'package:azmoon_saz/core/network/azmoon_saz_api.dart';
import 'package:azmoon_saz/features/descriptive_marking/data/descriptive_mark_repository.dart';

final class RemoteDescriptiveMarkRepository
    implements DescriptiveMarkRepository {
  RemoteDescriptiveMarkRepository(this._api);
  final AzmoonSazApi _api;

  @override
  Future<List<ApiDescriptiveAttempt>> list({required String examId}) async {
    try {
      return (await _api.listDescriptiveAttempts(examId)).items;
    } on DioException catch (error) {
      throw ApiFailure.fromDio(error);
    }
  }

  @override
  Future<ApiDescriptiveAttempt> mark({
    required String attemptId,
    required double? score,
    required String feedback,
  }) async {
    try {
      return await _api.markDescriptiveAttempt(
        attemptId,
        ApiDescriptiveMarkRequest(score: score, feedback: feedback),
      );
    } on DioException catch (error) {
      throw ApiFailure.fromDio(error);
    }
  }

  @override
  Future<Uint8List> downloadImage({
    required String attemptId,
    required String imageId,
  }) async {
    try {
      return Uint8List.fromList(
        await _api.downloadDescriptiveImage(attemptId, imageId),
      );
    } on DioException catch (error) {
      throw ApiFailure.fromDio(error);
    }
  }
}
