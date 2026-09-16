import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';

import 'package:azmoon_saz/core/network/azmoon_saz_api.dart';
import 'package:azmoon_saz/features/descriptive_participation/data/local_descriptive_repository.dart';

final class RemoteDescriptiveRepository implements DescriptiveRepository {
  RemoteDescriptiveRepository(this._api);
  final AzmoonSazApi _api;
  final Map<String, LocalDescriptiveAttempt> _cache = {};

  @override
  Future<LocalDescriptiveAttempt> read({
    required String ownerId,
    required String examId,
  }) async {
    final cached = _cache['$ownerId:$examId'];
    if (cached != null) return cached;
    final attempt = await _api.startMainAttempt(examId, 'main');
    final images = await _api.listDescriptiveImages(attempt.id);
    return _remember(
      _mapImages(
        attempt,
        ownerId: ownerId,
        examId: examId,
        images: images.items,
      ),
    );
  }

  @override
  Future<LocalDescriptiveAttempt?> pickAndAddImage({
    required String ownerId,
    required String examId,
  }) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['jpg', 'jpeg', 'png', 'webp'],
      withData: true,
    );
    if (result == null || result.files.isEmpty) return null;
    final file = result.files.single;
    final bytes = file.bytes;
    if (bytes == null || bytes.isEmpty) throw const InvalidAnswerImageFailure();
    final attempt = await _api.startMainAttempt(examId, 'main');
    try {
      final uploaded = await _api.uploadDescriptiveImage(
        attempt.id,
        MultipartFile.fromBytes(bytes, filename: file.name),
      );
      return _remember(
        _mapImages(
          attempt,
          ownerId: ownerId,
          examId: examId,
          images: [uploaded],
        ),
      );
    } on DioException {
      throw const InvalidAnswerImageFailure();
    }
  }

  @override
  Future<LocalDescriptiveAttempt> removeImage({
    required String ownerId,
    required String examId,
    required int index,
  }) async {
    final attempt = await _api.startMainAttempt(examId, 'main');
    final current =
        _cache['$ownerId:$examId'] ??
        _map(attempt, ownerId: ownerId, examId: examId);
    if (index >= 0 && index < current.pages.length) {
      await _api.deleteDescriptiveImage(attempt.id, current.pages[index].id);
    }
    final pages = [...current.pages];
    if (index >= 0 && index < pages.length) pages.removeAt(index);
    return _remember(
      LocalDescriptiveAttempt(
        ownerId: ownerId,
        examId: examId,
        pages: pages,
        submitted: false,
      ),
    );
  }

  @override
  Future<LocalDescriptiveAttempt> submit({
    required String ownerId,
    required String examId,
  }) async {
    final attempt = await _api.startMainAttempt(examId, 'main');
    final submitted = await _api.finalizeDescriptiveAttempt(attempt.id);
    final current = _cache['$ownerId:$examId'];
    return _remember(
      LocalDescriptiveAttempt(
        ownerId: ownerId,
        examId: examId,
        pages: current?.pages ?? const [],
        submitted: submitted.status == 'submitted',
      ),
    );
  }

  LocalDescriptiveAttempt _map(
    dynamic attempt, {
    required String ownerId,
    required String examId,
  }) => _mapImages(attempt, ownerId: ownerId, examId: examId, images: const []);

  LocalDescriptiveAttempt _mapImages(
    dynamic attempt, {
    required String ownerId,
    required String examId,
    required List<dynamic> images,
  }) {
    final source = images.isEmpty ? const <dynamic>[] : images;
    return LocalDescriptiveAttempt(
      ownerId: ownerId,
      examId: examId,
      pages: [
        for (final image in source)
          LocalAnswerImage(
            id: image.id as String,
            name: image.originalName as String,
            mimeType: image.mediaType as String,
            sizeBytes: image.byteSize as int,
            content: '',
          ),
      ],
      submitted: attempt.status == 'submitted',
    );
  }

  LocalDescriptiveAttempt _remember(LocalDescriptiveAttempt attempt) {
    _cache['${attempt.ownerId}:${attempt.examId}'] = attempt;
    return attempt;
  }
}
