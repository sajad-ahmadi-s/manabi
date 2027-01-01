import 'package:dart_mappable/dart_mappable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'dart:typed_data';

import 'package:manabi/features/descriptive_marking/models/written_submission.dart';
import 'package:manabi/features/descriptive_marking/logic/mark_rules.dart';
import 'package:manabi/features/descriptive_marking/data/descriptive_mark_repository.dart';

part 'local_descriptive_mark_repository.mapper.dart';

@MappableClass()
final class LocalDescriptiveMark with LocalDescriptiveMarkMappable {
  const LocalDescriptiveMark({
    required this.examId,
    required this.organizerId,
    required this.participantId,
    required this.score,
    required this.feedback,
    required this.released,
  });

  final String examId;
  final String organizerId;
  final String participantId;
  final double score;
  final String feedback;
  final bool released;
}

@MappableClass()
final class LocalDescriptiveMarks with LocalDescriptiveMarksMappable {
  const LocalDescriptiveMarks({this.marks = const []});

  final List<LocalDescriptiveMark> marks;
}

final class LocalDescriptiveMarkRepository
    implements DescriptiveMarkRepository {
  LocalDescriptiveMarkRepository(this._preferences);

  static const _key = 'local_descriptive.marks';
  final SharedPreferencesAsync _preferences;

  Future<void> save({
    required String examId,
    required String organizerId,
    required String participantId,
    required double score,
    required String feedback,
  }) async {
    final marks = await _read();
    final value = LocalDescriptiveMark(
      examId: examId,
      organizerId: organizerId,
      participantId: participantId,
      score: score,
      feedback: feedback,
      released: false,
    );
    final index = marks.indexWhere(
      (item) =>
          item.organizerId == organizerId &&
          item.examId == examId &&
          item.participantId == participantId,
    );
    if (index == -1) {
      marks.add(value);
    } else {
      marks[index] = value;
    }
    await _preferences.setString(
      _key,
      LocalDescriptiveMarks(marks: marks).toJson(),
    );
  }

  @override
  Future<List<WrittenSubmission>> list({
    required String examId,
    required String organizerId,
  }) async {
    final marks = (await _read()).where(
      (m) => m.examId == examId && m.organizerId == organizerId,
    );
    return List.generate(2, (i) {
      final id = 'participant-${i + 1}';
      final value = marks.where((m) => m.participantId == id).firstOrNull;
      return WrittenSubmission(
        id: id,
        name: '',
        sampleNumber: i + 1,
        images: const [],
        score: value?.score.toString(),
        feedback: value?.feedback ?? '',
      );
    });
  }

  @override
  Future<WrittenSubmission> mark({
    required String examId,
    required String organizerId,
    required WrittenSubmission submission,
    required WrittenMark mark,
  }) async {
    await save(
      examId: examId,
      organizerId: organizerId,
      participantId: submission.id,
      score: mark.score,
      feedback: mark.feedback,
    );
    return WrittenSubmission(
      id: submission.id,
      name: submission.name,
      sampleNumber: submission.sampleNumber,
      images: submission.images,
      score: mark.score.toString(),
      feedback: mark.feedback,
    );
  }

  @override
  Future<Uint8List> downloadImage({
    required String attemptId,
    required String imageId,
  }) => Future.error(UnsupportedError('Local marking has no remote images.'));

  Future<List<LocalDescriptiveMark>> readMarks(
    String organizerId,
    String examId,
  ) async => (await _read())
      .where((m) => m.organizerId == organizerId && m.examId == examId)
      .toList(growable: false);
  Future<List<LocalDescriptiveMark>> _read() async {
    final raw = await _preferences.getString(_key);
    if (raw == null || raw.isEmpty) return [];
    return LocalDescriptiveMarksMapper.fromJson(raw).marks;
  }
}
