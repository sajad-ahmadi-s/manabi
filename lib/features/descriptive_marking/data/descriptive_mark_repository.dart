import 'dart:typed_data';

import 'package:manabi/features/descriptive_marking/models/written_submission.dart';
import 'package:manabi/features/descriptive_marking/logic/mark_rules.dart';

abstract interface class DescriptiveMarkRepository {
  Future<List<WrittenSubmission>> list({
    required String examId,
    required String organizerId,
  });
  Future<WrittenSubmission> mark({
    required String examId,
    required String organizerId,
    required WrittenSubmission submission,
    required WrittenMark mark,
  });
  Future<Uint8List> downloadImage({
    required String attemptId,
    required String imageId,
  });
}
