import '../../../core/network/api_models.dart';

abstract interface class DescriptiveMarkRepository {
  Future<List<ApiDescriptiveAttempt>> list({required String examId});

  Future<ApiDescriptiveAttempt> mark({
    required String attemptId,
    required double? score,
    required String feedback,
  });
}
