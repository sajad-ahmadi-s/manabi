import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ui_kit/ui_kit.dart';

import 'package:azmoon_saz/app/l10n/app_localizations.dart';
import 'package:azmoon_saz/app/widgets/app_back_button.dart';
import 'package:azmoon_saz/features/authentication/cubit/authentication_cubit.dart';
import 'package:azmoon_saz/features/subscription/data/local_subscription_repository.dart';
import 'package:azmoon_saz/features/subscription/models/quota_snapshot.dart';
import 'package:azmoon_saz/features/subscription/models/subscription_plan.dart';

final class SubscriptionPage extends StatefulWidget {
  const SubscriptionPage({super.key});

  @override
  State<SubscriptionPage> createState() => _SubscriptionPageState();
}

final class _SubscriptionPageState extends State<SubscriptionPage> {
  QuotaSnapshot? _quota;
  SubscriptionPlan _selectedPlan = SubscriptionPlan.free;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_quota != null) return;
    final session = context.read<AuthenticationCubit>().state.session;
    if (session != null) _load(session.userId);
  }

  Future<void> _load(String ownerId) async {
    final quota = await context.read<SubscriptionRepository>().readQuota(
      ownerId: ownerId,
    );
    if (!mounted) return;
    setState(() {
      _quota = quota;
      _selectedPlan = quota.plan;
    });
  }

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final quota = _quota;
    final theme = UiTheme.of(context);
    return Scaffold(
      backgroundColor: theme.colors.cream0,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: const AppBackButton(),
        backgroundColor: theme.colors.cream0,
        surfaceTintColor: const Color(0x00000000),
        title: Text(text.subscription),
      ),
      body: quota == null
          ? const Center(child: UiProgressRing(value: 0, size: 48))
          : ListView(
              padding: EdgeInsets.fromLTRB(
                24,
                24,
                24,
                24 + MediaQuery.viewPaddingOf(context).bottom,
              ),
              children: [
                UiText.h1(text.subscriptionTitle),
                const SizedBox(height: 8),
                UiText.body(text.subscriptionDescription),
                const SizedBox(height: 24),
                _QuotaCard(
                  label: text.activeExamsQuota,
                  value: '${quota.activeExams} / ${quota.activeExamLimit}',
                  progress: quota.activeExams / quota.activeExamLimit,
                ),
                _QuotaCard(
                  label: text.participantsQuota,
                  value: '${quota.participants} / ${quota.participantLimit}',
                  progress: quota.participants / quota.participantLimit,
                ),
                _QuotaCard(
                  label: text.storageQuota,
                  value: '${(quota.storagePercent * 100).toStringAsFixed(0)}٪',
                  progress: quota.storagePercent,
                ),
                const SizedBox(height: 20),
                UiSelect(
                  label: text.plan,
                  value: _selectedPlan.name,
                  options: [
                    UiSelectOption(
                      value: SubscriptionPlan.free.name,
                      label: text.freePlan,
                    ),
                    UiSelectOption(
                      value: SubscriptionPlan.monthly.name,
                      label: text.monthlyPlan,
                    ),
                    UiSelectOption(
                      value: SubscriptionPlan.annual.name,
                      label: text.annualPlan,
                    ),
                  ],
                  onChanged: (value) => setState(
                    () => _selectedPlan = SubscriptionPlan.values.byName(value),
                  ),
                ),
                const SizedBox(height: 20),
                UiAction.primary(
                  label: text.savePlan,
                  leadingIcon: UiIconKind.check,
                  onPressed: _savePlan,
                ),
              ],
            ),
    );
  }

  Future<void> _savePlan() async {
    final session = context.read<AuthenticationCubit>().state.session;
    if (session == null) return;
    try {
      await context.read<SubscriptionRepository>().selectPlan(
        ownerId: session.userId,
        plan: _selectedPlan,
      );
    } on SubscriptionRemoteFailure {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.networkUnavailable),
          ),
        );
      }
      return;
    }
    if (mounted) _load(session.userId);
  }
}

final class _QuotaCard extends StatelessWidget {
  const _QuotaCard({
    required this.label,
    required this.value,
    required this.progress,
  });

  final String label;
  final String value;
  final double progress;

  @override
  Widget build(BuildContext context) => UiSurface(
    variant: UiSurfaceVariant.row,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: UiText.body(label)),
            UiText.h3(value),
          ],
        ),
        const SizedBox(height: 10),
        UiProgressBar(value: progress.clamp(0, 1)),
      ],
    ),
  );
}
