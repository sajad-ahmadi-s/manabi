import 'package:dart_mappable/dart_mappable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:manabi/features/subscription/data/local_subscription_repository.dart';
import 'package:manabi/features/subscription/logic/quota_rules.dart';
import 'package:manabi/features/subscription/models/quota_snapshot.dart';
import 'package:manabi/features/subscription/models/subscription_plan.dart';

part 'subscription_state.dart';
part 'subscription_cubit.mapper.dart';

final class SubscriptionCubit extends Cubit<SubscriptionState> {
  SubscriptionCubit(this._repository, this._ownerId, {DateTime Function()? now})
    : _now = now ?? DateTime.now,
      super(const SubscriptionState());
  final SubscriptionRepository _repository;
  final String _ownerId;
  final DateTime Function() _now;

  Future<void> load() async {
    if (isClosed || state.status == SubscriptionStatus.loading) return;
    emit(const SubscriptionState(status: SubscriptionStatus.loading));
    await _read();
  }

  Future<void> _read() async {
    try {
      final quota = await _repository.readQuota(ownerId: _ownerId);
      if (isClosed) return;
      emit(
        SubscriptionState(
          status: SubscriptionStatus.success,
          quota: quota,
          selectedPlan: quota.plan,
          entitlement: switch (quota.period) {
            final period? => effectiveStatus(period, _now()),
            null => null,
          },
        ),
      );
    } on Object catch (error) {
      if (isClosed) return;
      emit(
        SubscriptionState(
          status: SubscriptionStatus.error,
          issue: switch (error) {
            SubscriptionRemoteFailure(code: 'subscription_not_found') =>
              SubscriptionIssue.missing,
            _ => SubscriptionIssue.unavailable,
          },
        ),
      );
    }
  }

  void select(SubscriptionPlan plan) {
    if (isClosed ||
        state.status == SubscriptionStatus.loading ||
        state.quota?.plan == null) {
      return;
    }
    emit(
      state.copyWith(
        selectedPlan: plan,
        status: SubscriptionStatus.success,
        issue: null,
      ),
    );
  }

  Future<void> save() async {
    final plan = state.selectedPlan;
    if (isClosed ||
        state.status == SubscriptionStatus.loading ||
        plan == null ||
        state.quota?.plan == null) {
      return;
    }
    emit(state.copyWith(status: SubscriptionStatus.loading, issue: null));
    try {
      await _repository.selectPlan(ownerId: _ownerId, plan: plan);
    } on Object {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: SubscriptionStatus.error,
            issue: SubscriptionIssue.save,
          ),
        );
      }
      return;
    }
    if (!isClosed) await _read();
  }
}
