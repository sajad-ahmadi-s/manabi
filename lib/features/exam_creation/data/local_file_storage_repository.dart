import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:manabi/features/exam_creation/models/stored_file.dart';

sealed class FileStorageFailure implements Exception {
  const FileStorageFailure(this.code);

  final String code;
}

final class InvalidPdfFailure extends FileStorageFailure {
  const InvalidPdfFailure() : super('invalid_pdf');
}

final class FileTooLargeFailure extends FileStorageFailure {
  const FileTooLargeFailure() : super('file_too_large');
}

final class FileAccessDeniedFailure extends FileStorageFailure {
  const FileAccessDeniedFailure() : super('file_access_denied');
}

final class StorageQuotaExceededFailure extends FileStorageFailure {
  const StorageQuotaExceededFailure() : super('storage_quota_exceeded');
}

final class FileTransferFailure extends FileStorageFailure {
  const FileTransferFailure() : super('file_transfer_failed');
}

abstract interface class FileStorageRepository {
  Future<StoredFile?> pickAndUploadPdf({
    required String ownerId,
    required String examId,
  });
  Future<StoredFile?> readForOwner({
    required String ownerId,
    required String fileId,
  });
  Future<Uint8List?> readBytesForOwner({
    String? examId,
    required String ownerId,
    required String fileId,
  });
}

final class LocalFileStorageRepository implements FileStorageRepository {
  LocalFileStorageRepository(this._preferences);

  static const _filesKey = 'local_storage.files';
  static const _maxPdfBytes = 25 * 1024 * 1024;
  final SharedPreferencesAsync _preferences;

  @override
  Future<StoredFile?> pickAndUploadPdf({
    required String ownerId,
    required String examId,
  }) async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    if (file == null) return null;
    if (!file.name.toLowerCase().endsWith('.pdf')) {
      throw const InvalidPdfFailure();
    }
    if ((await file.length() ?? 0) > _maxPdfBytes) {
      throw const FileTooLargeFailure();
    }
    final bytes = await file.readAsBytes().onError<Exception>(
      (error, stackTrace) => throw const FileTransferFailure(),
    );
    return storeBooklet(ownerId: ownerId, name: file.name, bytes: bytes);
  }

  Future<StoredFile> storeBooklet({
    required String ownerId,
    required String name,
    required Uint8List bytes,
    String? id,
  }) async {
    if (bytes.length > _maxPdfBytes) throw const FileTooLargeFailure();
    if (bytes.length < 5 || String.fromCharCodes(bytes.take(5)) != '%PDF-') {
      throw const InvalidPdfFailure();
    }
    final stored = StoredFile(
      id: id ?? 'file-${DateTime.now().microsecondsSinceEpoch}',
      ownerId: ownerId,
      name: name,
      mimeType: 'application/pdf',
      sizeBytes: bytes.length,
    );
    final files = await _readFiles();
    final usedBytes = files.fold<int>(
      0,
      (sum, value) => sum + (int.tryParse(value['sizeBytes'] ?? '') ?? 0),
    );
    if (usedBytes + stored.sizeBytes > await _storageLimit(ownerId)) {
      throw const StorageQuotaExceededFailure();
    }
    files.add({
      'id': stored.id,
      'ownerId': stored.ownerId,
      'name': stored.name,
      'mimeType': stored.mimeType,
      'sizeBytes': '${stored.sizeBytes}',
      'content': base64Encode(bytes),
    });
    await _preferences.setString(_filesKey, jsonEncode(files));
    return stored;
  }

  @override
  Future<StoredFile?> readForOwner({
    required String ownerId,
    required String fileId,
  }) async {
    final file = (await _readFiles())
        .where((value) => value['id'] == fileId)
        .firstOrNull;
    if (file == null) return null;
    if (file['ownerId'] != ownerId) throw const FileAccessDeniedFailure();
    return _toStoredFile(file);
  }

  @override
  Future<Uint8List?> readBytesForOwner({
    String? examId,
    required String ownerId,
    required String fileId,
  }) async {
    final file = (await _readFiles())
        .where((value) => value['id'] == fileId)
        .firstOrNull;
    if (file == null) return null;
    if (file['ownerId'] != ownerId) throw const FileAccessDeniedFailure();
    final content = file['content'];
    if (content == null || content.isEmpty) return null;
    return Uint8List.fromList(base64Decode(content));
  }

  Future<List<Map<String, String>>> _readFiles() async {
    final raw = await _preferences.getString(_filesKey);
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw);
    if (decoded is! List) return [];
    return decoded
        .whereType<Map>()
        .map(
          (value) => value.map(
            (key, item) => MapEntry(key.toString(), item.toString()),
          ),
        )
        .toList();
  }

  StoredFile _toStoredFile(Map<String, String> value) => StoredFile(
    id: value['id']!,
    ownerId: value['ownerId']!,
    name: value['name']!,
    mimeType: value['mimeType']!,
    sizeBytes: int.parse(value['sizeBytes']!),
  );

  Future<int> _storageLimit(String ownerId) async {
    final plan = await _preferences.getString('subscription.$ownerId.plan');
    return switch (plan) {
      'monthly' => 500 * 1024 * 1024,
      'annual' => 2 * 1024 * 1024 * 1024,
      _ => 100 * 1024 * 1024,
    };
  }
}

extension on Iterable<Map<String, String>> {
  Map<String, String>? get firstOrNull => isEmpty ? null : first;
}
