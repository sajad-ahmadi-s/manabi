import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/widgets/app_action.dart';
import '../../../app/widgets/app_icon.dart';
import '../../settings/view/settings_page.dart';
import '../../authentication/view/authentication_page.dart';
import '../../descriptive_marking/view/descriptive_marking_page.dart';
import '../../subscription/view/subscription_page.dart';
import '../../exam_creation/view/exam_creation_page.dart';
import '../cubit/dashboard_cubit.dart';
import '../models/dashboard_exam.dart';
import '../models/dashboard_summary.dart';

final class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(text.dashboard),
        actions: [
          IconButton(
            tooltip: text.subscription,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const SubscriptionPage()),
            ),
            icon: const AppIcon(kind: AppIconKind.wallet),
          ),
          IconButton(
            tooltip: text.descriptiveMarking,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const DescriptiveMarkingPage(),
              ),
            ),
            icon: const AppIcon(kind: AppIconKind.pencil),
          ),
          IconButton(
            tooltip: text.account,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const AuthenticationPage(),
              ),
            ),
            icon: const AppIcon(kind: AppIconKind.user),
          ),
          IconButton(
            tooltip: text.settings,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const SettingsPage()),
            ),
            icon: const AppIcon(kind: AppIconKind.cog),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: BlocBuilder<DashboardCubit, DashboardState>(
        builder: (context, state) => switch (state.status) {
          DashboardStatus.initial || DashboardStatus.loading => const Center(
            child: CircularProgressIndicator(),
          ),
          DashboardStatus.error => _DashboardError(
            onRetry: context.read<DashboardCubit>().load,
          ),
          DashboardStatus.success => _DashboardContent(state: state),
        },
      ),
    );
  }
}

final class _DashboardContent extends StatelessWidget {
  const _DashboardContent({required this.state});

  final DashboardState state;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final summary = state.summary;
    if (summary == null) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 760;
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1180),
            child: SizedBox(
              height: constraints.maxHeight,
              child: ListView(
                padding: EdgeInsets.all(wide ? 32 : 20),
                children: [
                  _DashboardWelcome(),
                  const SizedBox(height: 24),
                  _SummaryGrid(summary: summary),
                  const SizedBox(height: 32),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          text.recentExams,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      AppAction(
                        label: text.createExam,
                        icon: Icons.add_rounded,
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const ExamCreationPage(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (wide)
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: 420,
                            mainAxisExtent: 196,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                          ),
                      itemCount: state.exams.length,
                      itemBuilder: (context, index) =>
                          _ExamCard(exam: state.exams[index]),
                    )
                  else
                    ...state.exams.map(
                      (exam) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _ExamCard(exam: exam),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

final class _DashboardWelcome extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    text.dashboardGreeting,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: colors.onPrimaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    text.dashboardDescription,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: colors.onPrimaryContainer,
                    ),
                  ),
                ],
              ),
            ),
            const AppIcon(kind: AppIconKind.sparkle, size: 52),
          ],
        ),
      ),
    );
  }
}

final class _SummaryGrid extends StatelessWidget {
  const _SummaryGrid({required this.summary});

  final DashboardSummary summary;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 600 ? 3 : 1;
        return GridView.count(
          crossAxisCount: columns,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: columns == 1 ? 3.4 : 1.45,
          children: [
            _SummaryCard(
              label: text.totalExams,
              value: '${summary.examCount}',
              icon: AppIconKind.clipboard,
            ),
            _SummaryCard(
              label: text.totalParticipants,
              value: '${summary.participantCount}',
              icon: AppIconKind.team,
            ),
            _SummaryCard(
              label: text.storageUsed,
              value: '${summary.storageUsedPercent}%',
              icon: AppIconKind.upload,
            ),
          ],
        );
      },
    );
  }
}

final class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final AppIconKind icon;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: colors.secondaryContainer,
              foregroundColor: colors.onSecondaryContainer,
              child: AppIcon(
                kind: icon,
                size: 22,
                color: colors.onSecondaryContainer,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(value, style: Theme.of(context).textTheme.titleLarge),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final class _ExamCard extends StatelessWidget {
  const _ExamCard({required this.exam});

  final DashboardExam exam;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final (label, color) = switch (exam.status) {
      DashboardExamStatus.draft => (text.examDraft, colors.outline),
      DashboardExamStatus.scheduled => (text.examScheduled, colors.primary),
      DashboardExamStatus.active => (text.examActive, colors.tertiary),
      DashboardExamStatus.closed => (text.examClosed, colors.onSurfaceVariant),
    };
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    exam.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: .12),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    label,
                    style: TextStyle(color: color, fontSize: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            if (exam.scheduleLabel case final String schedule)
              Text(schedule, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 10),
            Wrap(
              spacing: 16,
              runSpacing: 6,
              children: [
                AppIcon(
                  kind: AppIconKind.clipboard,
                  size: 17,
                  color: colors.onSurfaceVariant,
                ),
                const SizedBox(width: 5),
                Text('${exam.questionCount} ${text.questions}'),
                const SizedBox(width: 16),
                AppIcon(
                  kind: AppIconKind.team,
                  size: 17,
                  color: colors.onSurfaceVariant,
                ),
                const SizedBox(width: 5),
                Text('${exam.participantCount} ${text.participants}'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

final class _DashboardError extends StatelessWidget {
  const _DashboardError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(text.dashboardError),
          const SizedBox(height: 12),
          AppAction(label: text.retry, onPressed: onRetry),
        ],
      ),
    );
  }
}
