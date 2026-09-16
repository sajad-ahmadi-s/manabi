import 'package:dart_mappable/dart_mappable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:typed_data';

import 'package:azmoon_saz/core/network/api_models.dart';
import 'package:azmoon_saz/features/descriptive_marking/data/descriptive_mark_repository.dart';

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
      (item) => item.examId == examId && item.participantId == participantId,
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
  Future<List<ApiDescriptiveAttempt>> list({required String examId}) async =>
      const [];

  @override
  Future<ApiDescriptiveAttempt> mark({
    required String attemptId,
    required double? score,
    required String feedback,
  }) {
    throw UnsupportedError('Local marking uses save with organizer context.');
  }

  @override
  Future<Uint8List> downloadImage({
    required String attemptId,
    required String imageId,
  }) => Future.error(UnsupportedError('Local marking has no remote images.'));

  Future<List<LocalDescriptiveMark>> _read() async {
    final raw = await _preferences.getString(_key);
    if (raw == null || raw.isEmpty) return [];
    return LocalDescriptiveMarksMapper.fromJson(raw).marks;
  }
}
