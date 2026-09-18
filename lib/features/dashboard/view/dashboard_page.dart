import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ui_kit/ui_kit.dart';

import 'package:azmoon_saz/app/l10n/app_localizations.dart';
import 'package:azmoon_saz/app/widgets/app_action.dart';
import 'package:azmoon_saz/app/widgets/app_icon.dart';
import 'package:azmoon_saz/app/widgets/app_surface.dart';
import 'package:azmoon_saz/features/settings/view/settings_page.dart';
import 'package:azmoon_saz/features/authentication/view/authentication_page.dart';
import 'package:azmoon_saz/features/descriptive_marking/view/descriptive_marking_page.dart';
import 'package:azmoon_saz/features/descriptive_participation/view/descriptive_participation_page.dart';
import 'package:azmoon_saz/features/subscription/view/subscription_page.dart';
import 'package:azmoon_saz/features/exam_creation/view/exam_creation_page.dart';
import 'package:azmoon_saz/features/exam_creation/data/exam_repository.dart';
import 'package:azmoon_saz/features/exam_participation/view/exam_participation_page.dart';
import 'package:azmoon_saz/features/exam_participation/view/exam_code_page.dart';
import 'package:azmoon_saz/features/results/view/exam_results_page.dart';
import 'package:azmoon_saz/features/dashboard/cubit/dashboard_cubit.dart';
import 'package:azmoon_saz/features/dashboard/models/dashboard_exam.dart';
import 'package:azmoon_saz/features/dashboard/models/dashboard_summary.dart';
import 'package:azmoon_saz/features/dashboard/models/student_dashboard_attempt.dart';

final class DashboardPage extends StatelessWidget {
  const DashboardPage({
    super.key,
    this.canManageExams = true,
    this.isRemoteStudentMode = false,
    this.examRepository,
    this.studentDisplayName,
  });

  final bool canManageExams;
  final bool isRemoteStudentMode;
  final ExamRepository? examRepository;
  final String? studentDisplayName;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final theme = UiTheme.of(context);
    return Scaffold(
      backgroundColor: theme.colors.cream0,
      appBar: AppBar(
        backgroundColor: theme.colors.cream0,
        surfaceTintColor: const Color(0x00000000),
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
          ? _RemoteStudentDashboard(displayName: studentDisplayName)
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
                  examRepository: examRepository,
                ),
              },
            ),
    );
  }
}

final class _RemoteStudentDashboard extends StatelessWidget {
  const _RemoteStudentDashboard({this.displayName});

  final String? displayName;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DashboardCubit, DashboardState>(
      builder: (context, state) => switch (state.status) {
        DashboardStatus.initial ||
        DashboardStatus.loading => const _DashboardLoading(),
        DashboardStatus.error => _DashboardError(
          onRetry: context.read<DashboardCubit>().load,
        ),
        DashboardStatus.success => _StudentDashboardContent(
          state: state,
          displayName: displayName,
        ),
      },
    );
  }
}

final class _StudentDashboardContent extends StatelessWidget {
  const _StudentDashboardContent({required this.state, this.displayName});

  final DashboardState state;
  final String? displayName;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final name = displayName?.trim();
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 760;
        return RefreshIndicator(
          onRefresh: context.read<DashboardCubit>().load,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
              wide ? 32 : 24,
              wide ? 32 : 24,
              wide ? 32 : 24,
              (wide ? 32 : 24) + MediaQuery.viewPaddingOf(context).bottom,
            ),
            children: [
              AppSurface(
                padding: const EdgeInsets.all(28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const CircleAvatar(
                      radius: 30,
                      child: AppIcon(kind: AppIconKind.clipboard, size: 30),
                    ),
                    const SizedBox(height: 20),
                    if (name != null && name.isNotEmpty)
                      UiText.h2(text.studentDashboardGreetingNamed(name)),
                    UiText.h2(text.studentDashboardGreeting),
                    const SizedBox(height: 8),
                    UiText.body(text.studentDashboardDescription),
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
              if (state.studentAttempts.isNotEmpty) ...[
                const SizedBox(height: 28),
                UiText.h3(text.studentAttempts),
                const SizedBox(height: 12),
                ...state.studentAttempts.map(
                  (attempt) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _StudentAttemptCard(attempt: attempt),
                  ),
                ),
              ] else ...[
                const SizedBox(height: 24),
                UiText.small(text.studentNoAttempts),
              ],
            ],
          ),
        );
      },
    );
  }
}

final class _StudentAttemptCard extends StatelessWidget {
  const _StudentAttemptCard({required this.attempt});

  final StudentDashboardAttempt attempt;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final theme = UiTheme.of(context);
    final statusLabel = switch (attempt.status) {
      StudentAttemptStatus.inProgress => text.studentAttemptInProgress,
      StudentAttemptStatus.submitted => text.studentAttemptSubmitted,
      StudentAttemptStatus.timedOut => text.studentAttemptTimedOut,
    };
    final statusTone = switch (attempt.status) {
      StudentAttemptStatus.inProgress => UiPillTone.info,
      StudentAttemptStatus.submitted => UiPillTone.success,
      StudentAttemptStatus.timedOut => UiPillTone.neutral,
    };
    return AppSurface(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: UiText.h3(
                  attempt.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              UiPill(label: statusLabel, tone: statusTone),
            ],
          ),
          const SizedBox(height: 10),
          UiText.small(
            '${attempt.questionCount} ${text.questions}',
            color: theme.colors.ink2,
          ),
          const SizedBox(height: 16),
          if (attempt.status == StudentAttemptStatus.inProgress)
            AppAction(
              label: text.studentResumeExam,
              icon: Icons.play_arrow_rounded,
              onPressed: () => _openExam(context),
            )
          else if (attempt.resultReleased)
            AppAction(
              label: text.results,
              variant: AppActionVariant.secondary,
              icon: Icons.assessment_outlined,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ExamResultsPage(
                    examId: attempt.examId,
                    attemptId: attempt.id,
                    examTitle: attempt.title,
                  ),
                ),
              ),
            )
          else
            UiText.small(text.resultPending, color: theme.colors.ink2),
        ],
      ),
    );
  }

  void _openExam(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => attempt.type == StudentExamType.descriptive
            ? DescriptiveParticipationPage(
                examId: attempt.examId,
                title: attempt.title,
              )
            : ExamParticipationPage(
                examId: attempt.examId,
                title: attempt.title,
                questionCount: attempt.questionCount,
                durationMinutes: attempt.deadlineAt
                    .difference(attempt.startedAt)
                    .inMinutes,
              ),
      ),
    );
  }
}

final class _DashboardContent extends StatelessWidget {
  const _DashboardContent({
    required this.state,
    required this.canManageExams,
    this.examRepository,
  });

  final DashboardState state;
  final bool canManageExams;
  final ExamRepository? examRepository;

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
              child: RefreshIndicator(
                onRefresh: context.read<DashboardCubit>().load,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(
                    wide ? 32 : 20,
                    wide ? 32 : 20,
                    wide ? 32 : 20,
                    (wide ? 32 : 20) + MediaQuery.viewPaddingOf(context).bottom,
                  ),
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
                          examRepository: examRepository,
                          onLifecycleChanged: examRepository == null
                              ? null
                              : context.read<DashboardCubit>().load,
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
                            examRepository: examRepository,
                            onLifecycleChanged: examRepository == null
                                ? null
                                : context.read<DashboardCubit>().load,
                          ),
                        ),
                      ),
                  ],
                ),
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
    final theme = UiTheme.of(context);
    return UiSurface(
      padding: const EdgeInsets.all(24),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                UiText.h2(text.dashboardGreeting),
                const SizedBox(height: 8),
                UiText.body(
                  text.dashboardDescription,
                  color: theme.colors.ink2,
                ),
              ],
            ),
          ),
          UiIcon(kind: UiIconKind.sparkle, size: 48, color: theme.colors.ai4),
        ],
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
              icon: UiIconKind.clipboard,
            ),
            _SummaryCard(
              label: text.totalParticipants,
              value: '${summary.participantCount}',
              icon: UiIconKind.team,
            ),
            _SummaryCard(
              label: text.storageUsed,
              value: '${summary.storageUsedPercent}%',
              icon: UiIconKind.upload,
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
  final UiIconKind icon;

  @override
  Widget build(BuildContext context) {
    final theme = UiTheme.of(context);
    return UiSurface(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          UiIcon(kind: icon, size: 24, color: theme.colors.ai4),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                UiText.h3(value),
                UiText.small(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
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
    this.examRepository,
    this.onLifecycleChanged,
  });

  final DashboardExam exam;
  final String? bookletFileId;
  final bool canTakeExam;
  final bool canPreviewExam;
  final bool canViewResults;
  final ExamRepository? examRepository;
  final Future<void> Function()? onLifecycleChanged;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final label = switch (exam.status) {
      DashboardExamStatus.draft => text.examDraft,
      DashboardExamStatus.scheduled => text.examScheduled,
      DashboardExamStatus.active => text.examActive,
      DashboardExamStatus.closed => text.examClosed,
    };
    return UiSurface(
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
              UiPill(label: label, tone: _statusTone(exam.status)),
            ],
          ),
          const SizedBox(height: 18),
          if (exam.opensAt != null && exam.closesAt != null)
            _ExamTiming(exam: exam)
          else if (exam.scheduleLabel case final String schedule)
            UiText.small(schedule, color: UiTheme.of(context).colors.ink2),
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
              UiIcon(
                kind: UiIconKind.clipboard,
                size: 17,
                color: UiTheme.of(context).colors.ink2,
              ),
              const SizedBox(width: 5),
              Text('${exam.questionCount} ${text.questions}'),
              const SizedBox(width: 16),
              UiIcon(
                kind: UiIconKind.team,
                size: 17,
                color: UiTheme.of(context).colors.ink2,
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
                        title: exam.title,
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
                        title: exam.title,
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
          if (onLifecycleChanged != null &&
              (exam.status == DashboardExamStatus.draft ||
                  exam.status == DashboardExamStatus.scheduled ||
                  exam.status == DashboardExamStatus.closed)) ...[
            const SizedBox(height: 12),
            _LifecycleActions(
              exam: exam,
              repository: examRepository!,
              onChanged: onLifecycleChanged!,
            ),
          ],
        ],
      ),
    );
  }
}

final class _LifecycleActions extends StatelessWidget {
  const _LifecycleActions({
    required this.exam,
    required this.repository,
    required this.onChanged,
  });

  final DashboardExam exam;
  final ExamRepository repository;
  final Future<void> Function() onChanged;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    return Wrap(
      spacing: 8,
      children: [
        if (exam.status == DashboardExamStatus.draft ||
            exam.status == DashboardExamStatus.scheduled)
          AppAction(
            label: text.cancel,
            variant: AppActionVariant.danger,
            onPressed: () => _run(
              context,
              () => repository.cancel(ownerId: exam.ownerId, examId: exam.id),
            ),
          ),
        if (exam.status == DashboardExamStatus.closed)
          AppAction(
            label: text.archiveExam,
            variant: AppActionVariant.secondary,
            onPressed: () => _run(
              context,
              () => repository.archive(ownerId: exam.ownerId, examId: exam.id),
            ),
          ),
      ],
    );
  }

  Future<void> _run(
    BuildContext context,
    Future<void> Function() action,
  ) async {
    try {
      await action();
      if (context.mounted) await onChanged();
    } on ExamDraftFailure {
      if (!context.mounted) return;
      final text = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(text.networkUnavailable)));
    }
  }
}

final class _ExamTiming extends StatefulWidget {
  const _ExamTiming({required this.exam});

  final DashboardExam exam;

  @override
  State<_ExamTiming> createState() => _ExamTimingState();
}

final class _ExamTimingState extends State<_ExamTiming> {
  late DateTime _now;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _timer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final opensAt = widget.exam.opensAt!;
    final closesAt = widget.exam.closesAt!;
    final text = AppLocalizations.of(context)!;
    final colors = UiTheme.of(context).colors;
    final localizations = MaterialLocalizations.of(context);
    final start = localizations.formatTimeOfDay(
      TimeOfDay.fromDateTime(opensAt),
      alwaysUse24HourFormat: true,
    );
    final end = localizations.formatTimeOfDay(
      TimeOfDay.fromDateTime(closesAt),
      alwaysUse24HourFormat: true,
    );
    final timeWindow = text.examTimeWindow(end, start);
    final status = _now.isBefore(opensAt)
        ? text.examStartsIn(_formatRemaining(opensAt.difference(_now), text))
        : _now.isBefore(closesAt)
        ? text.examRemaining(_formatRemaining(closesAt.difference(_now), text))
        : text.examEnded;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        UiText.small(timeWindow, color: colors.ink2),
        const SizedBox(height: 3),
        UiText.small(status, color: colors.ai4),
      ],
    );
  }
}

String _formatRemaining(Duration remaining, AppLocalizations text) {
  if (remaining.inDays > 0) return text.examTimeDays(remaining.inDays);
  if (remaining.inHours > 0) return text.examTimeHours(remaining.inHours);
  return text.examTimeMinutes(remaining.inMinutes.clamp(1, 59));
}

UiPillTone _statusTone(DashboardExamStatus status) {
  return switch (status) {
    DashboardExamStatus.draft => UiPillTone.neutral,
    DashboardExamStatus.scheduled => UiPillTone.info,
    DashboardExamStatus.active => UiPillTone.success,
    DashboardExamStatus.closed => UiPillTone.warning,
  };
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
            const Row(
              children: [
                Expanded(child: _LoadingCard()),
                SizedBox(width: 12),
                Expanded(child: _LoadingCard()),
                SizedBox(width: 12),
                Expanded(child: _LoadingCard()),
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
