import 'dart:typed_data';

import 'package:manabi/features/results/data/results_repository.dart';
import 'package:dart_mappable/dart_mappable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:manabi/features/descriptive_marking/models/written_submission.dart';
import 'package:manabi/features/descriptive_marking/data/descriptive_mark_repository.dart';
import 'package:manabi/features/descriptive_marking/logic/mark_rules.dart';

part 'marking_state.dart';
part 'marking_cubit.mapper.dart';

final class MarkingCubit extends Cubit<MarkingState> {
  MarkingCubit(
    this._repository, {
    required this.organizerId,
    required this.examId,
    this.results,
  }) : super(const MarkingState());
  final DescriptiveMarkRepository _repository;
  final String organizerId;
  final String examId;
  final ResultsRepository? results;

  Future<void> load() async {
    if (isClosed || state.busy || state.drafts.isNotEmpty) return;
    emit(const MarkingState(status: MarkingStatus.loading));
    try {
      final items = await _repository.list(
        examId: examId,
        organizerId: organizerId,
      );
      if (isClosed) return;
      var locked = false;
      if (results != null &&
          items.isNotEmpty &&
          items.every((i) => i.score != null)) {
        try {
          locked = (await results!.readForOrganizer(
            organizerId: organizerId,
            examId: examId,
          )).released;
        } on ResultsNotReadyFailure {
          // A written exam can be marked before its release window opens.
          locked = false;
        }
      }
      if (isClosed) return;
      emit(
        MarkingState(
          status: MarkingStatus.success,
          items: items,
          locked: locked,
        ),
      );
      if (items.isNotEmpty) await select(items.first);
    } on Object {
      if (!isClosed) {
        emit(
          const MarkingState(
            status: MarkingStatus.error,
            issue: MarkIssue.unavailable,
          ),
        );
      }
    }
  }

  Future<void> select(WrittenSubmission item, [int page = 0]) async {
    if (isClosed || state.busy || !state.items.contains(item)) return;
    if (item.images.isEmpty) {
      emit(
        MarkingState(
          status: MarkingStatus.success,
          items: state.items,
          drafts: state.drafts,
          locked: state.locked,
          selected: item,
        ),
      );
      return;
    }
    if (page < 0 || page >= item.images.length) return;
    emit(
      MarkingState(
        status: MarkingStatus.loading,
        items: state.items,
        drafts: state.drafts,
        locked: state.locked,
        selected: item,
        page: page,
      ),
    );
    try {
      final bytes = await _repository.downloadImage(
        attemptId: item.id,
        imageId: item.images[page],
      );
      if (!isClosed) {
        emit(state.copyWith(status: MarkingStatus.success, image: bytes));
      }
    } on Object {
      if (!isClosed) {
        emit(
          state.copyWith(status: MarkingStatus.error, issue: MarkIssue.image),
        );
      }
    }
  }

  void edit({String? score, String? feedback}) {
    final item = state.selected;
    if (isClosed || item == null || state.busy || state.locked) return;
    final current = state.drafts[item.id];
    final draft = (
      score: score ?? current?.score ?? item.score ?? '',
      feedback: feedback ?? current?.feedback ?? item.feedback,
    );
    final drafts = {...state.drafts};
    if (draft.score == (item.score ?? '') && draft.feedback == item.feedback) {
      drafts.remove(item.id);
    } else {
      drafts[item.id] = draft;
    }
    emit(
      state.copyWith(
        drafts: Map<String, MarkDraft>.unmodifiable(drafts),
        event: null,
        issue: state.issue == MarkIssue.image ? MarkIssue.image : null,
      ),
    );
  }

  Future<void> save(String raw, String feedback) async {
    final item = state.selected;
    if (isClosed ||
        state.locked ||
        state.busy ||
        item == null ||
        state.issue == MarkIssue.image ||
        state.issue == MarkIssue.closed) {
      return;
    }
    final result = validateMark(raw, feedback);
    if (result.value == null) {
      emit(
        state.copyWith(
          status: MarkingStatus.error,
          issue: result.issue,
          event: null,
        ),
      );
      return;
    }
    emit(
      state.copyWith(status: MarkingStatus.loading, issue: null, event: null),
    );
    try {
      final updated = await _repository.mark(
        examId: examId,
        organizerId: organizerId,
        submission: item,
        mark: result.value!,
      );
      if (isClosed) return;
      emit(
        state.copyWith(
          status: MarkingStatus.success,
          items: List<WrittenSubmission>.unmodifiable(
            state.items.map((e) => e.id == item.id ? updated : e),
          ),
          selected: updated,
          drafts: Map<String, MarkDraft>.unmodifiable(
            {...state.drafts}..remove(item.id),
          ),
          event: MarkEvent.saved,
        ),
      );
    } on Object catch (error) {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: MarkingStatus.error,
            locked: error == MarkIssue.closed,
            issue: error is MarkIssue ? error : MarkIssue.unavailable,
          ),
        );
      }
    }
  }
}
