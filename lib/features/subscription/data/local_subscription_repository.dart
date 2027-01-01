import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart';

import 'package:manabi/core/network/api_failure.dart';
import 'package:manabi/core/network/azmoon_saz_api.dart';

import 'package:manabi/features/subscription/models/quota_snapshot.dart';
import 'package:manabi/features/subscription/models/subscription_plan.dart';

abstract interface class SubscriptionRepository {
  Future<QuotaSnapshot> readQuota({required String ownerId});
  Future<void> selectPlan({
    required String ownerId,
    required SubscriptionPlan plan,
  });
}

final class LocalSubscriptionRepository implements SubscriptionRepository {
  LocalSubscriptionRepository(this._preferences);

  final SharedPreferencesAsync _preferences;

  @override
  Future<QuotaSnapshot> readQuota({required String ownerId}) async {
    final planName = await _preferences.getString(_planKey(ownerId));
    final plan = switch (planName) {
      'monthly' => SubscriptionPlan.monthly,
      'annual' => SubscriptionPlan.annual,
      _ => SubscriptionPlan.free,
    };
    final limits = switch (plan) {
      SubscriptionPlan.free => (3, 100, 50 * 1024 * 1024),
      SubscriptionPlan.monthly => (25, 1000, 500 * 1024 * 1024),
      SubscriptionPlan.annual => (100, 5000, 2 * 1024 * 1024 * 1024),
    };
    final activeExams =
        await _preferences.getInt(_activeExamsKey(ownerId)) ?? 0;
    final participants =
        await _preferences.getInt(_participantsKey(ownerId)) ?? 0;
    final storageBytes = await _preferences.getInt(_storageKey(ownerId)) ?? 0;
    return QuotaSnapshot(
      plan: plan,
      activeExams: activeExams,
      activeExamLimit: limits.$1,
      participants: participants,
      participantLimit: limits.$2,
      storageBytes: storageBytes,
      storageLimitBytes: limits.$3,
    );
  }

  @override
  Future<void> selectPlan({
    required String ownerId,
    required SubscriptionPlan plan,
  }) => _preferences.setString(_planKey(ownerId), plan.name);

  String _planKey(String ownerId) => 'subscription.$ownerId.plan';
  String _activeExamsKey(String ownerId) =>
      'subscription.$ownerId.active_exams';
  String _participantsKey(String ownerId) =>
      'subscription.$ownerId.participants';
  String _storageKey(String ownerId) => 'subscription.$ownerId.storage_bytes';
}

final class RemoteSubscriptionRepository implements SubscriptionRepository {
  RemoteSubscriptionRepository(this._api);

  final AzmoonSazApi _api;

  @override
  Future<QuotaSnapshot> readQuota({required String ownerId}) async {
    try {
      final value = await _api.readSubscription();
      return QuotaSnapshot(
        period: (
          status: switch (value.status) {
            'active' => EntitlementStatus.active,
            'expired' => EntitlementStatus.expired,
            'cancelled' => EntitlementStatus.cancelled,
            _ => throw const SubscriptionRemoteFailure('invalid_subscription'),
          },
          start: value.periodStartsAt,
          end: value.periodEndsAt,
          publications: value.publications,
          publicationLimit: value.publicationLimit,
        ),
        activeExams: value.activeExams,
        activeExamLimit: value.activeExamLimit,
        participants: value.mainParticipants,
        participantLimit: value.mainParticipantLimit,
        storageBytes: value.storageBytes,
        storageLimitBytes: value.storageLimitBytes,
      );
    } on DioException catch (error) {
      throw SubscriptionRemoteFailure(ApiFailure.fromDio(error).code);
    }
  }

  @override
  Future<void> selectPlan({
    required String ownerId,
    required SubscriptionPlan plan,
  }) => throw const SubscriptionRemoteFailure('subscription_read_only');
}

final class SubscriptionRemoteFailure implements Exception {
  const SubscriptionRemoteFailure(this.code);

  final String code;
}
