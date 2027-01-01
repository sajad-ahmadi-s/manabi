import 'dart:convert';
import 'dart:typed_data';

import 'package:manabi/features/descriptive_participation/logic/written_rules.dart';
import 'package:manabi/features/exam_creation/data/local_file_storage_repository.dart';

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
    this.attemptId,
    this.deadline,
    this.serverTime,
    this.expired = false,
  });

  final String ownerId;
  final String examId;
  final List<LocalAnswerImage> pages;
  final bool submitted;
  final bool expired;
  final String? attemptId;
  final DateTime? deadline;
  final DateTime? serverTime;
}

@MappableClass()
final class LocalDescriptiveAttempts with LocalDescriptiveAttemptsMappable {
  const LocalDescriptiveAttempts({this.attempts = const []});

  final List<LocalDescriptiveAttempt> attempts;
}

typedef AnswerUpload = ({String name, Uint8List bytes, String mediaType});

Future<AnswerUpload?> pickAnswerPage() async {
  final file = await FilePicker.pickFile(
    type: FileType.custom,
    allowedExtensions: const ['jpg', 'jpeg', 'png', 'webp'],
  );
  if (file == null) return null;
  if ((await file.length() ?? 0) > maxPageBytes) throw WrittenIssue.tooLarge;
  final bytes = await file.readAsBytes();
  final mediaType = answerMediaType(bytes);
  if (mediaType == null) throw WrittenIssue.invalidImage;
  return (name: file.name, bytes: bytes, mediaType: mediaType);
}

abstract interface class DescriptiveRepository {
  Future<Uint8List> readPage(
    LocalDescriptiveAttempt attempt,
    LocalAnswerImage page,
  );
  Future<LocalDescriptiveAttempt> read({
    required String ownerId,
    required String examId,
    String? attemptId,
  });
  Future<Uint8List?> booklet(
    LocalDescriptiveAttempt attempt, {
    String? fileId,
    String? examOwnerId,
  });
  Future<void> add(LocalDescriptiveAttempt attempt, AnswerUpload upload);
  Future<void> removeImage(LocalDescriptiveAttempt attempt, String imageId);
  Future<void> submit(LocalDescriptiveAttempt attempt);
}

final class LocalDescriptiveRepository implements DescriptiveRepository {
  LocalDescriptiveRepository(this._preferences, this._files);
  final FileStorageRepository _files;

  @override
  Future<Uint8List> readPage(
    LocalDescriptiveAttempt attempt,
    LocalAnswerImage page,
  ) async => base64Decode(page.content);
  static const _key = 'local_descriptive.attempts';

  final SharedPreferencesAsync _preferences;

  @override
  Future<LocalDescriptiveAttempt> read({
    required String ownerId,
    required String examId,
    String? attemptId,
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
  Future<Uint8List?> booklet(
    LocalDescriptiveAttempt attempt, {
    String? fileId,
    String? examOwnerId,
  }) async {
    final id = fileId;
    if (id == null) return null;
    return _files.readBytesForOwner(
      ownerId: examOwnerId ?? attempt.ownerId,
      fileId: id,
      examId: attempt.examId,
    );
  }

  @override
  Future<void> add(LocalDescriptiveAttempt attempt, AnswerUpload upload) async {
    final page = LocalAnswerImage(
      id: 'image-${DateTime.now().microsecondsSinceEpoch}',
      name: upload.name,
      mimeType: upload.mediaType,
      sizeBytes: upload.bytes.length,
      content: base64Encode(upload.bytes),
    );
    await _save(attempt.copyWith(pages: [...attempt.pages, page]));
  }

  @override
  Future<void> removeImage(LocalDescriptiveAttempt attempt, String imageId) =>
      _save(
        attempt.copyWith(
          pages: attempt.pages.where((p) => p.id != imageId).toList(),
        ),
      );
  @override
  Future<void> submit(LocalDescriptiveAttempt attempt) =>
      _save(attempt.copyWith(submitted: true));

  Future<List<LocalDescriptiveAttempt>> submittedForExam(String examId) async =>
      (await _readAttempts())
          .where((a) => a.examId == examId && a.submitted)
          .toList(growable: false);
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
