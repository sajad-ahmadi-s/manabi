import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';

import 'package:azmoon_saz/core/network/api_failure.dart';
import 'package:azmoon_saz/core/network/azmoon_saz_api.dart';
import 'package:azmoon_saz/features/exam_creation/models/stored_file.dart';
import 'package:azmoon_saz/features/exam_creation/data/local_file_storage_repository.dart';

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
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf'],
      withData: true,
    );
    if (result == null || result.files.isEmpty) return null;
    final file = result.files.single;
    final bytes = file.bytes;
    if (!file.name.toLowerCase().endsWith('.pdf') ||
        file.size > _maximumPdfBytes ||
        bytes == null ||
        !_isPdf(bytes)) {
      throw const InvalidPdfFailure();
    }
    try {
      final response = await _api.uploadBooklet(
        examId,
        MultipartFile.fromBytes(bytes, filename: file.name),
      );
      return StoredFile(
        id: response.fileId,
        ownerId: ownerId,
        name: file.name,
        mimeType: 'application/pdf',
        sizeBytes: file.size,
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
    required String ownerId,
    required String fileId,
  }) async {
    try {
      return Uint8List.fromList(await _api.downloadOrganizerBooklet(fileId));
    } on DioException catch (error) {
      final failure = ApiFailure.fromDio(error);
      if (failure.code == 'exam_not_found' || failure.code == 'access_denied') {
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
