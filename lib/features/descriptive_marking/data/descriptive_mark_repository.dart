import 'package:azmoon_saz/core/network/api_models.dart';
import 'dart:typed_data';

abstract interface class DescriptiveMarkRepository {
  Future<List<ApiDescriptiveAttempt>> list({required String examId});

  Future<ApiDescriptiveAttempt> mark({
    required String attemptId,
    required double? score,
    required String feedback,
  });

  Future<Uint8List> downloadImage({
    required String attemptId,
    required String imageId,
  });
}
