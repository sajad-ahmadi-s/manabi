import 'dart:convert';

import 'package:dart_mappable/dart_mappable.dart';
import 'package:file_picker/file_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'local_descriptive_repository.mapper.dart';

@MappableClass()
final class LocalAnswerImage with LocalAnswerImageMappable {
  const LocalAnswerImage({
    required this.id,
    required this.name,
    required this.mimeType,
    required this.sizeBytes,
    required this.content,
  });

  final String id;
  final String name;
  final String mimeType;
  final int sizeBytes;
  final String content;
}

@MappableClass()
final class LocalDescriptiveAttempt with LocalDescriptiveAttemptMappable {
  const LocalDescriptiveAttempt({
    required this.ownerId,
    required this.examId,
    required this.pages,
    required this.submitted,
  });

  final String ownerId;
  final String examId;
  final List<LocalAnswerImage> pages;
  final bool submitted;
}

@MappableClass()
final class LocalDescriptiveAttempts with LocalDescriptiveAttemptsMappable {
  const LocalDescriptiveAttempts({this.attempts = const []});

  final List<LocalDescriptiveAttempt> attempts;
}

sealed class DescriptiveStorageFailure implements Exception {
  const DescriptiveStorageFailure(this.code);

  final String code;
}

final class InvalidAnswerImageFailure extends DescriptiveStorageFailure {
  const InvalidAnswerImageFailure() : super('invalid_image');
}

final class AnswerImageTooLargeFailure extends DescriptiveStorageFailure {
  const AnswerImageTooLargeFailure() : super('image_too_large');
}

abstract interface class DescriptiveRepository {
  Future<LocalDescriptiveAttempt> read({
    required String ownerId,
    required String examId,
  });
  Future<LocalDescriptiveAttempt?> pickAndAddImage({
    required String ownerId,
    required String examId,
  });
  Future<LocalDescriptiveAttempt> removeImage({
    required String ownerId,
    required String examId,
    required int index,
  });
  Future<LocalDescriptiveAttempt> submit({
    required String ownerId,
    required String examId,
  });
}

final class LocalDescriptiveRepository implements DescriptiveRepository {
  LocalDescriptiveRepository(this._preferences);

  static const _key = 'local_descriptive.attempts';
  static const _maxImageBytes = 10 * 1024 * 1024;
  final SharedPreferencesAsync _preferences;

  @override
  Future<LocalDescriptiveAttempt> read({
    required String ownerId,
    required String examId,
  }) async {
    return (await _readAttempts())
            .where(
              (value) => value.ownerId == ownerId && value.examId == examId,
            )
            .firstOrNull ??
        LocalDescriptiveAttempt(
          ownerId: ownerId,
          examId: examId,
          pages: const [],
          submitted: false,
        );
  }

  @override
  Future<LocalDescriptiveAttempt?> pickAndAddImage({
    required String ownerId,
    required String examId,
  }) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png'],
      withData: true,
    );
    if (result == null || result.files.isEmpty) return null;
    final file = result.files.single;
    final bytes = file.bytes;
    if (bytes == null || bytes.isEmpty) throw const InvalidAnswerImageFailure();
    if (file.size > _maxImageBytes) throw const AnswerImageTooLargeFailure();
    final extension = file.extension?.toLowerCase();
    final mimeType = extension == 'png' ? 'image/png' : 'image/jpeg';
    final current = await read(ownerId: ownerId, examId: examId);
    if (current.submitted) return current;
    final updated = LocalDescriptiveAttempt(
      ownerId: ownerId,
      examId: examId,
      pages: [
        ...current.pages,
        LocalAnswerImage(
          id: 'image-${DateTime.now().microsecondsSinceEpoch}',
          name: file.name,
          mimeType: mimeType,
          sizeBytes: file.size,
          content: base64Encode(bytes),
        ),
      ],
      submitted: false,
    );
    await _save(updated);
    return updated;
  }

  @override
  Future<LocalDescriptiveAttempt> removeImage({
    required String ownerId,
    required String examId,
    required int index,
  }) async {
    final current = await read(ownerId: ownerId, examId: examId);
    if (current.submitted) return current;
    final pages = [...current.pages]..removeAt(index);
    final updated = LocalDescriptiveAttempt(
      ownerId: ownerId,
      examId: examId,
      pages: pages,
      submitted: false,
    );
    await _save(updated);
    return updated;
  }

  @override
  Future<LocalDescriptiveAttempt> submit({
    required String ownerId,
    required String examId,
  }) async {
    final current = await read(ownerId: ownerId, examId: examId);
    final updated = LocalDescriptiveAttempt(
      ownerId: ownerId,
      examId: examId,
      pages: current.pages,
      submitted: true,
    );
    await _save(updated);
    return updated;
  }

  Future<List<LocalDescriptiveAttempt>> _readAttempts() async {
    final raw = await _preferences.getString(_key);
    if (raw == null || raw.isEmpty) return [];
    return LocalDescriptiveAttemptsMapper.fromJson(raw).attempts;
  }

  Future<void> _save(LocalDescriptiveAttempt attempt) async {
    final attempts = await _readAttempts();
    final index = attempts.indexWhere(
      (value) =>
          value.ownerId == attempt.ownerId && value.examId == attempt.examId,
    );
    if (index == -1) {
      attempts.add(attempt);
    } else {
      attempts[index] = attempt;
    }
    await _preferences.setString(
      _key,
      LocalDescriptiveAttempts(attempts: attempts).toJson(),
    );
  }
}

extension on Iterable<LocalDescriptiveAttempt> {
  LocalDescriptiveAttempt? get firstOrNull => isEmpty ? null : first;
}
