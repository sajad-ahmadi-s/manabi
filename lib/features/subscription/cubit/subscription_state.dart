part of 'subscription_cubit.dart';

enum SubscriptionStatus { initial, loading, success, error }

enum SubscriptionIssue { missing, unavailable, save }

@MappableClass(generateMethods: GenerateMethods.copy | GenerateMethods.equals)
final class SubscriptionState with SubscriptionStateMappable {
  const SubscriptionState({
    this.status = SubscriptionStatus.initial,
    this.quota,
    this.selectedPlan,
    this.entitlement,
    this.issue,
  });
  final SubscriptionStatus status;
  final QuotaSnapshot? quota;
  final SubscriptionPlan? selectedPlan;
  final EntitlementStatus? entitlement;
  final SubscriptionIssue? issue;
}
