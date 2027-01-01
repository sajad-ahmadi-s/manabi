import 'dart:convert';
import 'dart:typed_data';

import 'package:manabi/core/network/azmoon_saz_api.dart';
import 'package:manabi/features/subscription/data/local_subscription_repository.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:manabi/features/subscription/cubit/subscription_cubit.dart';
import 'package:manabi/features/subscription/logic/quota_rules.dart';
import 'package:manabi/features/subscription/models/quota_snapshot.dart';
import 'package:manabi/features/subscription/models/subscription_plan.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('quota counts retain exact units and period boundaries use UTC', () {
    expect(quotaValue(1878, 50000000), '1,878 / 50,000,000');
    expect(
      periodTime(DateTime.parse('2026-12-31T01:05:03.123+03:30')),
      '2026-12-30 21:35:03',
    );
    expect(storagePercentage(1, 4, persian: true), '25٪');
    expect(storagePercentage(1, 4, persian: false), '25%');
  });

  test('connected usage does not imply an annual plan', () async {
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
      ..httpClientAdapter = _QuotaAdapter();
    addTearDown(dio.close);
    final repo = RemoteSubscriptionRepository(AzmoonSazApi(dio));
    final quota = await repo.readQuota(ownerId: 'owner');
    expect(quota.plan, isNull);
    expect(quota.period!.publications, 2);
    expect(quota.period!.publicationLimit, 2);
    expect(quota.period!.start, DateTime.utc(2025));
    expect(quota.period!.end, DateTime.utc(2030));
    expect(quota.participants, 4);
    expect(quota.participantLimit, 6);
    expect(
      () => repo.selectPlan(ownerId: 'owner', plan: SubscriptionPlan.monthly),
      throwsA(isA<SubscriptionRemoteFailure>()),
    );
  });

  test('status respects explicit cancellation and half-open period', () {
    SubscriptionPeriod period(EntitlementStatus status) => (
      status: status,
      start: DateTime.utc(2025),
      end: DateTime.utc(2030),
      publications: 0,
      publicationLimit: 0,
    );
    final active = period(EntitlementStatus.active);
    expect(
      effectiveStatus(active, DateTime.utc(2024)),
      EntitlementStatus.upcoming,
    );
    expect(effectiveStatus(active, active.start), EntitlementStatus.active);
    expect(effectiveStatus(active, active.end), EntitlementStatus.expired);
    for (final status in [
      EntitlementStatus.expired,
      EntitlementStatus.cancelled,
    ]) {
      expect(effectiveStatus(period(status), active.start), status);
    }
    expect(limitReached(0, 0), isTrue);
    expect(quotaProgress(0, 0), 0);
    expect(quotaProgress(5, 4), 1);
    expect(quotaProgress(1, 4), 0.25);
  });

  test('missing, unavailable, retry and read-only guards', () async {
    final adapter = _QuotaAdapter()..status = 404;
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
      ..httpClientAdapter = adapter;
    addTearDown(dio.close);
    final cubit = SubscriptionCubit(
      RemoteSubscriptionRepository(AzmoonSazApi(dio)),
      'owner',
      now: () => DateTime.utc(2030),
    );
    addTearDown(cubit.close);
    final states = <SubscriptionStatus>[];
    final sub = cubit.stream.listen((s) => states.add(s.status));
    addTearDown(sub.cancel);
    await cubit.load();
    expect(cubit.state.issue, SubscriptionIssue.missing);
    adapter.status = 503;
    await cubit.load();
    expect(cubit.state.issue, SubscriptionIssue.unavailable);
    expect(cubit.state.quota, isNull);
    adapter.status = 200;
    await cubit.load();
    expect(cubit.state.entitlement, EntitlementStatus.expired);
    cubit.select(SubscriptionPlan.annual);
    await cubit.save();
    expect(cubit.state.selectedPlan, isNull);
    expect(states, [
      SubscriptionStatus.loading,
      SubscriptionStatus.error,
      SubscriptionStatus.loading,
      SubscriptionStatus.error,
      SubscriptionStatus.loading,
      SubscriptionStatus.success,
    ]);
  });

  test('local plans persist for the selected owner only', () async {
    final repo = LocalSubscriptionRepository(_Storage());
    final cubit = SubscriptionCubit(repo, 'a');
    addTearDown(cubit.close);
    await cubit.load();
    expect(cubit.state.selectedPlan, SubscriptionPlan.free);
    cubit.select(SubscriptionPlan.monthly);
    await cubit.save();
    expect(cubit.state.quota!.activeExamLimit, 25);
    expect((await repo.readQuota(ownerId: 'a')).plan, SubscriptionPlan.monthly);
    expect((await repo.readQuota(ownerId: 'b')).plan, SubscriptionPlan.free);
  });
}

final class _QuotaAdapter implements HttpClientAdapter {
  int status = 200;
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    expect(options.path, '/v1/me/subscription');
    expect(options.method, 'GET');
    return ResponseBody.fromString(
      jsonEncode(
        status == 200
            ? {
                'status': 'active',
                'period_starts_at': '2025-01-01T00:00:00Z',
                'period_ends_at': '2030-01-01T00:00:00Z',
                'active_exams': 1,
                'active_exam_limit': 3,
                'main_participants': 4,
                'main_participant_limit': 6,
                'publications': 2,
                'publication_limit': 2,
                'storage_bytes': 0,
                'storage_limit_bytes': 0,
              }
            : {
                'error': {
                  'code': status == 404
                      ? 'subscription_not_found'
                      : 'internal_error',
                },
              },
      ),
      status,
      headers: {
        'content-type': ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

final class _Storage extends Fake implements SharedPreferencesAsync {
  final values = <String, String>{};
  @override
  Future<int?> getInt(String key) async => null;
  @override
  Future<String?> getString(String key) async => values[key];
  @override
  Future<void> setString(String key, String value) async {
    values[key] = value;
  }
}
