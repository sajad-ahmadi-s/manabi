import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ui_kit/ui_kit.dart';

import 'package:manabi/app/l10n/app_localizations.dart';
import 'package:manabi/app/widgets/app_back_button.dart';
import 'package:manabi/features/authentication/cubit/authentication_cubit.dart';
import 'package:manabi/features/authentication/models/account_role.dart';
import 'package:manabi/features/authentication/view/access_denied_page.dart';
import 'package:manabi/features/subscription/cubit/subscription_cubit.dart';
import 'package:manabi/features/subscription/data/local_subscription_repository.dart';
import 'package:manabi/features/subscription/logic/quota_rules.dart';
import 'package:manabi/features/subscription/models/quota_snapshot.dart';
import 'package:manabi/features/subscription/models/subscription_plan.dart';

final class SubscriptionPage extends StatelessWidget {
  const SubscriptionPage({super.key});
  @override
  Widget build(BuildContext context) {
    final session = context.select(
      (AuthenticationCubit auth) => auth.state.session,
    );
    if (session == null || session.role != AccountRole.organizer) {
      return const AccessDeniedPage();
    }
    final text = AppLocalizations.of(context)!;
    final theme = UiTheme.of(context);
    return BlocProvider(
      key: ValueKey(session.userId),
      create: (context) => SubscriptionCubit(
        context.read<SubscriptionRepository>(),
        session.userId,
      )..load(),
      child: Scaffold(
        backgroundColor: theme.colors.cream0,
        appBar: AppBar(
          automaticallyImplyLeading: false,
          leading: const AppBackButton(),
          backgroundColor: theme.colors.cream0,
          surfaceTintColor: const Color(0x00000000),
          title: Text(text.subscription),
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 780),
              child: BlocBuilder<SubscriptionCubit, SubscriptionState>(
                builder: (context, state) {
                  if (state.quota != null) return _Usage(state: state);
                  if (state.status != SubscriptionStatus.error) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: UiSurface(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          UiText.h3(text.subscriptionTitle),
                          const SizedBox(height: 12),
                          UiText.body(
                            state.issue == SubscriptionIssue.missing
                                ? text.noSubscription
                                : text.subscriptionUnavailable,
                          ),
                          const SizedBox(height: 20),
                          UiAction.primary(
                            label: text.retry,
                            onPressed: context.read<SubscriptionCubit>().load,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

final class _Usage extends StatelessWidget {
  const _Usage({required this.state});
  final SubscriptionState state;
  @override
  Widget build(BuildContext context) {
    final quota = state.quota!;
    final text = AppLocalizations.of(context)!;
    final cards = [
      _QuotaCard(
        label: quota.period == null
            ? text.activeExamsQuota
            : text.scheduledActiveQuota,
        used: quota.activeExams,
        limit: quota.activeExamLimit,
      ),
      if (quota.period case final period?)
        _QuotaCard(
          label: text.publicationQuota,
          used: period.publications,
          limit: period.publicationLimit,
        ),
      _QuotaCard(
        label: quota.period == null
            ? text.participantsQuota
            : text.mainParticipantQuota,
        used: quota.participants,
        limit: quota.participantLimit,
      ),
      _QuotaCard(
        label: text.byteQuota,
        used: quota.storageBytes,
        limit: quota.storageLimitBytes,
        percentage: quota.plan != null && quota.storageLimitBytes > 0,
      ),
    ];
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (quota.period case final period?)
          _ManagedPlan(period: period, status: state.entitlement!)
        else
          _LocalPlans(state: state),
        const SizedBox(height: 24),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 4,
          children: [
            UiText.h3(text.quotaUsage),
            UiText.small(text.usedOfLimit),
          ],
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, bounds) {
            final wide =
                bounds.maxWidth >= MediaQuery.textScalerOf(context).scale(640);
            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final card in cards)
                  SizedBox(
                    width: wide ? (bounds.maxWidth - 12) / 2 : bounds.maxWidth,
                    child: card,
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

final class _ManagedPlan extends StatelessWidget {
  const _ManagedPlan({required this.period, required this.status});
  final SubscriptionPeriod period;
  final EntitlementStatus status;
  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final (label, tone) = switch (status) {
      EntitlementStatus.active => (text.entitlementActive, UiPillTone.success),
      EntitlementStatus.upcoming => (text.entitlementUpcoming, UiPillTone.info),
      EntitlementStatus.cancelled => (
        text.entitlementCancelled,
        UiPillTone.neutral,
      ),
      EntitlementStatus.expired => (
        text.entitlementExpired,
        UiPillTone.warning,
      ),
    };
    return UiSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 8,
            runSpacing: 8,
            children: [
              UiText.h3(text.subscriptionTitle),
              UiPill(label: label, tone: tone),
            ],
          ),
          const SizedBox(height: 8),
          UiText.body(text.managedSubscription),
          for (final (name, time) in [
            (text.periodStart, period.start),
            (text.periodEnd, period.end),
          ]) ...[
            const SizedBox(height: 12),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 8,
              runSpacing: 4,
              children: [
                UiText.small(name),
                Text(periodTime(time), textDirection: TextDirection.ltr),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

final class _LocalPlans extends StatelessWidget {
  const _LocalPlans({required this.state});
  final SubscriptionState state;
  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final cubit = context.read<SubscriptionCubit>();
    final saving = state.status == SubscriptionStatus.loading;
    final labels = {
      SubscriptionPlan.free: text.freePlan,
      SubscriptionPlan.monthly: text.monthlyPlan,
      SubscriptionPlan.annual: text.annualPlan,
    };
    return UiSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 8,
            runSpacing: 8,
            children: [
              UiText.h3(text.localPlan),
              UiPill(label: labels[state.quota!.plan]!, tone: UiPillTone.info),
            ],
          ),
          const SizedBox(height: 16),
          UiSelect(
            label: text.plan,
            enabled: !saving,
            value: state.selectedPlan!.name,
            options: [
              for (final plan in SubscriptionPlan.values)
                UiSelectOption(value: plan.name, label: labels[plan]!),
            ],
            onChanged: (value) =>
                cubit.select(SubscriptionPlan.values.byName(value)),
          ),
          if (state.issue == SubscriptionIssue.save) ...[
            const SizedBox(height: 12),
            Semantics(
              liveRegion: true,
              child: UiInlineMessage(
                title: text.planSaveFailed,
                tone: UiFeedbackTone.danger,
              ),
            ),
          ],
          const SizedBox(height: 16),
          UiAction.primary(
            label: text.savePlan,
            leadingIcon: UiIconKind.check,
            isLoading: saving,
            onPressed: saving ? null : cubit.save,
          ),
        ],
      ),
    );
  }
}

final class _QuotaCard extends StatelessWidget {
  const _QuotaCard({
    required this.label,
    required this.used,
    this.percentage = false,
    required this.limit,
  });
  final String label;
  final bool percentage;
  final int used;
  final int limit;
  @override
  Widget build(BuildContext context) => UiSurface(
    variant: UiSurfaceVariant.row,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 8,
          runSpacing: 4,
          children: [
            UiText.body(label),
            Text(quotaValue(used, limit), textDirection: TextDirection.ltr),
            if (percentage)
              Text(
                storagePercentage(
                  used,
                  limit,
                  persian: Localizations.localeOf(context).languageCode == 'fa',
                ),
                textDirection: TextDirection.ltr,
              ),
          ],
        ),
        if (limitReached(used, limit))
          UiText.small(AppLocalizations.of(context)!.limitReached),
        const SizedBox(height: 10),
        UiProgressBar(value: quotaProgress(used, limit)),
      ],
    ),
  );
}
