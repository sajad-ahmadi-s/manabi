import 'dart:typed_data';

import 'package:dart_mappable/dart_mappable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:manabi/features/exam_participation/logic/attempt_rules.dart';
import 'package:manabi/features/descriptive_participation/data/local_descriptive_repository.dart';
import 'package:manabi/features/descriptive_participation/logic/written_rules.dart';

part 'written_state.dart';
part 'written_cubit.mapper.dart';

final class WrittenCubit extends Cubit<WrittenState> {
  WrittenCubit(
    this._repository,
    this._pick, {
    this.sample,
    required this.ownerId,
    required this.examId,
    this.attemptId,
    this.bookletFileId,
    this.examOwnerId,
  }) : super(const WrittenState());

  final DateTime _clockOrigin = DateTime.now().toUtc();
  final Stopwatch _elapsed = Stopwatch()..start();
  DateTime get _now => _clockOrigin.add(_elapsed.elapsed);
  final DescriptiveRepository _repository;
  final Future<AnswerUpload?> Function() _pick;
  final Future<AnswerUpload> Function()? sample;
  final String ownerId;
  final String examId;
  final String? attemptId;
  final String? bookletFileId;
  final String? examOwnerId;

  Stream<Duration> countdown(DateTime deadline) async* {
    while (!isClosed && state.localDeadline == deadline) {
      final left = timeLeft(deadline, _now);
      yield left;
      if (left == Duration.zero) {
        if (!isClosed && state.writable) await load();
        return;
      }
      await Future<void>.delayed(const Duration(seconds: 1));
    }
  }

  Future<void> load() => _run();

  Future<void> previewPage(String id) async {
    final attempt = state.attempt;
    if (isClosed || attempt == null) return;
    final page = attempt.pages.where((p) => p.id == id).firstOrNull;
    if (page == null) return;
    emit(
      state.copyWith(previewId: id, previewBytes: null, previewFailed: false),
    );
    try {
      final bytes = await _repository.readPage(attempt, page);
      if (!isClosed && state.previewId == id) {
        emit(state.copyWith(previewBytes: bytes));
      }
    } on Object {
      if (!isClosed && state.previewId == id) {
        emit(state.copyWith(previewFailed: true));
      }
    }
  }

  void closePreview() {
    if (!isClosed) {
      emit(
        state.copyWith(
          previewId: null,
          previewBytes: null,
          previewFailed: false,
        ),
      );
    }
  }

  Future<void> add() => _add(_pick);
  Future<void> addSample() => _add(sample!);
  Future<void> _add(Future<AnswerUpload?> Function() pick) =>
      _run((attempt) async {
        final upload = await pick();
        if (upload == null || isClosed || _expired) return;
        final issue = checkPage(
          attempt.pages.map((p) => p.sizeBytes),
          upload.bytes.length,
        );
        if (issue != null) throw issue;
        await _repository.add(attempt, upload);
      });
  Future<void> remove(String id) => _run((a) => _repository.removeImage(a, id));
  Future<void> submit() async {
    if (state.attempt?.pages.isNotEmpty != true) return;
    await _run(_repository.submit);
  }

  bool get _expired =>
      state.localDeadline != null &&
      timeLeft(state.localDeadline!, _now) == Duration.zero;
  Future<void> _run([
    Future<void> Function(LocalDescriptiveAttempt)? change,
  ]) async {
    if (state.status == WrittenStatus.loading ||
        (change != null && !state.writable)) {
      return;
    }
    emit(state.copyWith(status: WrittenStatus.loading, issue: null));
    try {
      if (change != null && !_expired) await change(state.attempt!);
      if (isClosed) return;
      final attempt = await _repository.read(
        ownerId: ownerId,
        examId: examId,
        attemptId: state.attempt?.attemptId ?? attemptId,
      );
      if (!isClosed) {
        emit(
          state.copyWith(
            attempt: attempt,
            localDeadline: localWrittenDeadline(
              attempt.deadline,
              attempt.serverTime,
              _now,
            ),
            status: WrittenStatus.success,
          ),
        );
      }
    } on Object catch (error) {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: WrittenStatus.error,
            issue: error is WrittenIssue ? error : WrittenIssue.unavailable,
          ),
        );
      }
    }
  }

  void closeBooklet() => emit(state.copyWith(open: false));
  Future<void> retryBooklet() async {
    if (state.loadingBooklet) return;
    emit(state.copyWith(booklet: null));
    await openBooklet();
  }

  Future<void> openBooklet() async {
    if (state.attempt == null) return;
    if (state.loadingBooklet) {
      emit(state.copyWith(open: true));
      return;
    }
    emit(state.copyWith(open: true, bookletIssue: null));
    if (state.booklet != null) return;
    emit(state.copyWith(loadingBooklet: true));
    try {
      final bytes = await _repository.booklet(
        state.attempt!,
        fileId: bookletFileId,
        examOwnerId: examOwnerId,
      );
      final issue = checkBooklet(bytes);
      if (!isClosed) {
        emit(
          state.copyWith(
            loadingBooklet: false,
            bookletIssue: issue,
            booklet: issue == null ? bytes : null,
          ),
        );
      }
    } on Object catch (error) {
      if (!isClosed) {
        emit(
          state.copyWith(
            loadingBooklet: false,
            bookletIssue: error is BookletIssue
                ? error
                : BookletIssue.unavailable,
          ),
        );
      }
    }
  }
}
