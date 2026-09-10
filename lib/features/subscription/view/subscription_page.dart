import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/widgets/app_action.dart';
import '../../../app/widgets/app_icon.dart';
import '../../authentication/cubit/authentication_cubit.dart';
import '../data/local_subscription_repository.dart';
import '../models/quota_snapshot.dart';
import '../models/subscription_plan.dart';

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
    final quota = await LocalSubscriptionRepository(
      SharedPreferencesAsync(),
    ).readQuota(ownerId: ownerId);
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
    return Scaffold(
      appBar: AppBar(
        title: Text(text.subscription),
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const AppIcon(kind: AppIconKind.right),
        ),
      ),
      body: quota == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Text(
                  text.subscriptionTitle,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(text.subscriptionDescription),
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
                DropdownButtonFormField<SubscriptionPlan>(
                  initialValue: _selectedPlan,
                  decoration: InputDecoration(labelText: text.plan),
                  items: [
                    DropdownMenuItem(
                      value: SubscriptionPlan.free,
                      child: Text(text.freePlan),
                    ),
                    DropdownMenuItem(
                      value: SubscriptionPlan.monthly,
                      child: Text(text.monthlyPlan),
                    ),
                    DropdownMenuItem(
                      value: SubscriptionPlan.annual,
                      child: Text(text.annualPlan),
                    ),
                  ],
                  onChanged: (value) => setState(() {
                    if (value != null) _selectedPlan = value;
                  }),
                ),
                const SizedBox(height: 20),
                AppAction(
                  label: text.savePlan,
                  icon: Icons.check_rounded,
                  onPressed: _savePlan,
                ),
              ],
            ),
    );
  }

  Future<void> _savePlan() async {
    final session = context.read<AuthenticationCubit>().state.session;
    if (session == null) return;
    await LocalSubscriptionRepository(
      SharedPreferencesAsync(),
    ).selectPlan(ownerId: session.userId, plan: _selectedPlan);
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
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(label)),
              Text(value),
            ],
          ),
          const SizedBox(height: 10),
          LinearProgressIndicator(value: progress.clamp(0, 1)),
        ],
      ),
    ),
  );
}
