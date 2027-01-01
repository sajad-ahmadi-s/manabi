import 'package:manabi/features/exam_creation/models/exam_draft.dart';
import 'package:dart_mappable/dart_mappable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:manabi/features/authentication/models/account_role.dart';
import 'package:manabi/features/demo/data/demo_repository.dart';

part 'demo_state.dart';
part 'demo_cubit.mapper.dart';

final class DemoCubit extends Cubit<DemoState> {
  DemoCubit(this._repository) : super(const DemoState());
  final DemoRepository _repository;
  Future<ExamDraft?> draft(String id) async {
    if (state.busy || state.role != AccountRole.organizer) return null;
    emit(state.copyWith(status: DemoStatus.loading));
    try {
      final draft = await _repository.draft(state.generation, id);
      if (!isClosed) emit(state.copyWith(status: DemoStatus.success));
      return draft;
    } on Object {
      if (!isClosed) emit(state.copyWith(status: DemoStatus.error));
      return null;
    }
  }

  Future<void> restore() => _run(_repository.restore);
  Future<void> enter(AccountRole role) => _run(() => _repository.enter(role));
  Future<void> reset() =>
      _run(() => _repository.enter(AccountRole.organizer, reset: true));
  Future<void> exit() => _run(() async {
    await _repository.exit();
    return null;
  });
  Future<void> _run(Future<DemoSession?> Function() action) async {
    if (state.busy) return;
    emit(state.copyWith(status: DemoStatus.loading));
    try {
      final session = await action();
      if (!isClosed) {
        emit(
          DemoState(
            status: DemoStatus.success,
            role: session?.role,
            generation: session?.generation ?? 0,
          ),
        );
      }
    } on Object {
      if (!isClosed) emit(state.copyWith(status: DemoStatus.error));
    }
  }
}
