import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';

import 'package:manabi/core/network/api_failure.dart';
import 'package:manabi/core/network/azmoon_saz_api.dart';
import 'package:manabi/features/exam_creation/models/stored_file.dart';
import 'package:manabi/features/exam_creation/data/local_file_storage_repository.dart';

/// Uploads organizer booklets to the private API object store.
final class RemoteFileStorageRepository implements FileStorageRepository {
  RemoteFileStorageRepository(this._api);

  static const _maximumPdfBytes = 25 * 1024 * 1024;

  final AzmoonSazApi _api;

  @override
  Future<StoredFile?> pickAndUploadPdf({
    required String ownerId,
    required String examId,
  }) async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['pdf'],
    );
    if (file == null) return null;
    try {
      if ((await file.length() ?? 0) > _maximumPdfBytes) {
        throw const FileTooLargeFailure();
      }
      if (!file.name.toLowerCase().endsWith('.pdf')) {
        throw const InvalidPdfFailure();
      }
      final bytes = await file.readAsBytes();
      if (bytes.length > _maximumPdfBytes) throw const FileTooLargeFailure();
      if (!_isPdf(bytes)) {
        throw const InvalidPdfFailure();
      }
      final response = await _api.uploadBooklet(
        examId,
        MultipartFile.fromBytes(bytes, filename: file.name),
      );
      return StoredFile(
        id: response.fileId,
        ownerId: ownerId,
        name: file.name,
        mimeType: 'application/pdf',
        sizeBytes: bytes.length,
      );
    } on DioException catch (error) {
      throw _fileFailure(ApiFailure.fromDio(error));
    } on FileStorageFailure {
      rethrow;
    } on Object {
      throw const FileTransferFailure();
    }
  }

  @override
  Future<StoredFile?> readForOwner({
    required String ownerId,
    required String fileId,
  }) => Future<StoredFile?>.value();

  @override
  Future<Uint8List?> readBytesForOwner({
    String? examId,
    required String ownerId,
    required String fileId,
  }) async {
    try {
      return Uint8List.fromList(
        await _api.downloadOrganizerBooklet(examId ?? fileId),
      );
    } on DioException catch (error) {
      final failure = ApiFailure.fromDio(error);
      if (failure.statusCode == 404) return null;
      if (failure.statusCode == 403 ||
          failure.statusCode == 401 ||
          failure.code == 'access_denied') {
        throw const FileAccessDeniedFailure();
      }
      throw const FileTransferFailure();
    }
  }

  bool _isPdf(Uint8List bytes) =>
      bytes.length >= 5 && String.fromCharCodes(bytes.take(5)) == '%PDF-';

  FileStorageFailure _fileFailure(ApiFailure failure) => switch (failure.code) {
    'invalid_upload' || 'invalid_request' => const InvalidPdfFailure(),
    'quota_exceeded' => const StorageQuotaExceededFailure(),
    'access_denied' || 'invalid_session' => const FileAccessDeniedFailure(),
    _ => const FileTransferFailure(),
  };
}
