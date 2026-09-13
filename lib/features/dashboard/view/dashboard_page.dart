import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/widgets/app_action.dart';
import '../../../app/widgets/app_icon.dart';
import '../../../app/widgets/app_surface.dart';
import '../../settings/view/settings_page.dart';
import '../../authentication/view/authentication_page.dart';
import '../../descriptive_marking/view/descriptive_marking_page.dart';
import '../../subscription/view/subscription_page.dart';
import '../../exam_creation/view/exam_creation_page.dart';
import '../../exam_participation/view/exam_participation_page.dart';
import '../../exam_participation/view/exam_code_page.dart';
import '../../results/view/exam_results_page.dart';
import '../cubit/dashboard_cubit.dart';
import '../models/dashboard_exam.dart';
import '../models/dashboard_summary.dart';

final class DashboardPage extends StatelessWidget {
  const DashboardPage({
    super.key,
    this.canManageExams = true,
    this.isRemoteStudentMode = false,
  });

  final bool canManageExams;
  final bool isRemoteStudentMode;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(text.dashboard),
        actions: [
          if (canManageExams)
            IconButton(
              tooltip: text.subscription,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const SubscriptionPage(),
                ),
              ),
              icon: const AppIcon(kind: AppIconKind.wallet),
            ),
          if (canManageExams)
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
      body: isRemoteStudentMode
          ? const _RemoteStudentDashboard()
          : BlocBuilder<DashboardCubit, DashboardState>(
              builder: (context, state) => switch (state.status) {
                DashboardStatus.initial ||
                DashboardStatus.loading => const _DashboardLoading(),
                DashboardStatus.error => _DashboardError(
                  onRetry: context.read<DashboardCubit>().load,
                ),
                DashboardStatus.success => _DashboardContent(
                  state: state,
                  canManageExams: canManageExams,
                ),
              },
            ),
    );
  }
}

final class _RemoteStudentDashboard extends StatelessWidget {
  const _RemoteStudentDashboard();

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            AppSurface(
              padding: const EdgeInsets.all(28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 30,
                    child: const AppIcon(kind: AppIconKind.clipboard, size: 30),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    text.studentDashboardGreeting,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    text.studentDashboardDescription,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 24),
                  AppAction(
                    label: text.enterExamCode,
                    icon: Icons.login_rounded,
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const ExamCodePage(),
                      ),
                    ),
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

final class _DashboardContent extends StatelessWidget {
  const _DashboardContent({required this.state, required this.canManageExams});

  final DashboardState state;
  final bool canManageExams;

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
                      if (canManageExams)
                        AppAction(
                          label: text.createExam,
                          icon: Icons.add_rounded,
                          onPressed: () async {
                            await Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const ExamCreationPage(),
                              ),
                            );
                            if (context.mounted) {
                              await context.read<DashboardCubit>().load();
                            }
                          },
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
                            mainAxisExtent: 300,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                          ),
                      itemCount: state.exams.length,
                      itemBuilder: (context, index) => _ExamCard(
                        exam: state.exams[index],
                        canTakeExam:
                            !canManageExams &&
                            state.exams[index].status !=
                                DashboardExamStatus.closed,
                        bookletFileId: state.exams[index].bookletFileId,
                        canPreviewExam: canManageExams,
                        canViewResults:
                            canManageExams ||
                            state.exams[index].status ==
                                DashboardExamStatus.closed,
                      ),
                    )
                  else
                    ...state.exams.map(
                      (exam) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _ExamCard(
                          exam: exam,
                          canTakeExam:
                              !canManageExams &&
                              exam.status != DashboardExamStatus.closed,
                          bookletFileId: exam.bookletFileId,
                          canPreviewExam: canManageExams,
                          canViewResults:
                              canManageExams ||
                              exam.status == DashboardExamStatus.closed,
                        ),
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
            AppIcon(
              kind: AppIconKind.sparkle,
              size: 52,
              color: colors.onPrimaryContainer,
            ),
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
    return AppSurface(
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
    );
  }
}

final class _ExamCard extends StatelessWidget {
  const _ExamCard({
    required this.exam,
    this.bookletFileId,
    this.canTakeExam = false,
    this.canPreviewExam = false,
    this.canViewResults = false,
  });

  final DashboardExam exam;
  final String? bookletFileId;
  final bool canTakeExam;
  final bool canPreviewExam;
  final bool canViewResults;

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
    return AppSurface(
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
          if (canPreviewExam &&
              (exam.status == DashboardExamStatus.scheduled ||
                  exam.status == DashboardExamStatus.active) &&
              exam.publicCode != null) ...[
            const SizedBox(height: 12),
            _ExamCode(code: exam.publicCode!),
          ],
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
          if (canTakeExam) ...[
            const SizedBox(height: 18),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: AppAction(
                label: text.startExam,
                icon: Icons.play_arrow_rounded,
                onPressed: () async {
                  await Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ExamParticipationPage(
                        examId: exam.id,
                        examOwnerId: exam.ownerId,
                        bookletFileId: bookletFileId,
                        questionCount: exam.questionCount,
                        durationMinutes: exam.durationMinutes,
                      ),
                    ),
                  );
                  if (context.mounted) {
                    await context.read<DashboardCubit>().load();
                  }
                },
              ),
            ),
          ],
          if (canPreviewExam) ...[
            const SizedBox(height: 18),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: AppAction(
                label: text.previewExam,
                variant: AppActionVariant.secondary,
                icon: Icons.visibility_outlined,
                onPressed: () async {
                  await Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ExamParticipationPage(
                        examId: exam.id,
                        examOwnerId: exam.ownerId,
                        bookletFileId: bookletFileId,
                        questionCount: exam.questionCount,
                        durationMinutes: exam.durationMinutes,
                        isPreview: true,
                      ),
                    ),
                  );
                  if (context.mounted) {
                    await context.read<DashboardCubit>().load();
                  }
                },
              ),
            ),
          ],
          if (canViewResults) ...[
            const SizedBox(height: 12),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: AppAction(
                label: text.results,
                variant: AppActionVariant.quiet,
                icon: Icons.assessment_outlined,
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ExamResultsPage(examId: exam.id),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

final class _ExamCode extends StatelessWidget {
  const _ExamCode({required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.secondaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 4, 8),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    text.examAccessCode,
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                  const SizedBox(height: 2),
                  SelectableText(
                    code,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: text.copy,
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: code));
                if (context.mounted) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(text.examCodeCopied)));
                }
              },
              icon: const Icon(Icons.copy_rounded),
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

final class _DashboardLoading extends StatelessWidget {
  const _DashboardLoading();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1180),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            AppSurface(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _LoadingBlock(
                    width: 220,
                    color: colors.surfaceContainerHighest,
                  ),
                  const SizedBox(height: 12),
                  _LoadingBlock(
                    width: 340,
                    color: colors.surfaceContainerHighest,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                const Expanded(child: _LoadingCard()),
                const SizedBox(width: 12),
                const Expanded(child: _LoadingCard()),
                const SizedBox(width: 12),
                const Expanded(child: _LoadingCard()),
              ],
            ),
            const SizedBox(height: 24),
            const _LoadingCard(height: 140),
            const SizedBox(height: 12),
            const _LoadingCard(height: 140),
          ],
        ),
      ),
    );
  }
}

final class _LoadingCard extends StatelessWidget {
  const _LoadingCard({this.height = 92});

  final double height;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return AppSurface(
      padding: const EdgeInsets.all(20),
      child: SizedBox(
        height: height,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _LoadingBlock(width: 56, color: colors.surfaceContainerHighest),
            const SizedBox(height: 12),
            _LoadingBlock(width: 120, color: colors.surfaceContainerHighest),
          ],
        ),
      ),
    );
  }
}

final class _LoadingBlock extends StatelessWidget {
  const _LoadingBlock({required this.width, required this.color});

  final double width;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999),
      ),
      child: SizedBox(width: width, height: 14),
    );
  }
}
