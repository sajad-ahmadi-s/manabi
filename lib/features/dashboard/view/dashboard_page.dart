import 'package:manabi/app/widgets/app_toast.dart';
import 'package:manabi/app/widgets/app_icon_button.dart';
import 'package:manabi/features/demo/cubit/demo_cubit.dart';
import 'package:manabi/features/demo/widgets/demo_panel.dart';

import 'dart:async';

import 'package:manabi/features/exam_creation/widgets/authoring_summary.dart';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ui_kit/ui_kit.dart';

import 'package:manabi/app/l10n/app_localizations.dart';
import 'package:manabi/app/widgets/app_action.dart';
import 'package:manabi/features/settings/view/settings_button.dart';
import 'package:manabi/app/widgets/app_surface.dart';
import 'package:manabi/features/settings/view/settings_page.dart';
import 'package:manabi/features/authentication/view/authentication_page.dart';
import 'package:manabi/features/descriptive_marking/view/descriptive_marking_page.dart';
import 'package:manabi/features/descriptive_participation/view/descriptive_participation_page.dart';
import 'package:manabi/features/subscription/view/subscription_page.dart';
import 'package:manabi/features/exam_creation/view/exam_creation_page.dart';
import 'package:manabi/features/exam_creation/data/exam_repository.dart';
import 'package:manabi/features/exam_participation/view/exam_participation_page.dart';
import 'package:manabi/features/exam_participation/view/exam_code_page.dart';
import 'package:manabi/features/results/view/exam_results_page.dart';
import 'package:manabi/features/dashboard/cubit/dashboard_cubit.dart';
import 'package:manabi/features/dashboard/models/dashboard_exam.dart';
import 'package:manabi/features/dashboard/models/dashboard_summary.dart';
import 'package:manabi/features/dashboard/models/student_dashboard_attempt.dart';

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
          if (canManageExams &&
              context.read<DemoCubit?>()?.state.active != true)
            AppIconButton(
              tooltip: text.subscription,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const SubscriptionPage(),
                ),
              ),
              icon: UiIconKind.wallet,
            ),
          if (context.read<DemoCubit?>()?.state.active != true)
            AppIconButton(
              tooltip: text.account,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const AuthenticationPage(),
                ),
              ),
              icon: UiIconKind.user,
            ),
          SettingsButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const SettingsPage()),
            ),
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
    final dashboard = context.read<DashboardCubit>();
    final active = state.studentAttempts.where(
      (a) => a.status == StudentAttemptStatus.inProgress,
    );
    final history = state.studentAttempts.where(
      (a) => a.status != StudentAttemptStatus.inProgress,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 760;
        return RefreshIndicator(
          onRefresh: context.read<DashboardCubit>().load,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  wide ? 32 : 24,
                  wide ? 32 : 24,
                  wide ? 32 : 24,
                  (wide ? 32 : 24) + MediaQuery.viewPaddingOf(context).bottom,
                ),
                children: [
                  UiSurface(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        UiText.h2(
                          name != null && name.isNotEmpty
                              ? text.studentDashboardGreetingNamed(name)
                              : text.studentDashboardGreeting,
                        ),
                        const SizedBox(height: 8),
                        UiText.body(text.studentDashboardDescription),
                        const SizedBox(height: 16),
                        AppAction(
                          wrapLabel: true,
                          label: text.enterExamCode,
                          icon: UiIconKind.play,
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => ExamCodePage(
                                onFinished: () {
                                  if (!dashboard.isClosed) dashboard.load();
                                },
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (state.studentAttempts.isNotEmpty) ...[
                    for (final group in [
                      (text.resumeHeading, active),
                      (text.studentAttempts, history),
                    ])
                      if (group.$2.isNotEmpty) ...[
                        const SizedBox(height: 24),
                        UiText.h3(group.$1),
                        for (final attempt in group.$2)
                          Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: _StudentAttemptCard(attempt: attempt),
                          ),
                      ],
                  ] else ...[
                    const SizedBox(height: 24),
                    UiText.small(text.studentNoAttempts),
                  ],
                ],
              ),
            ),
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
    return UiSurface(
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
            '${attempt.type == StudentExamType.descriptive ? text.descriptive : text.multipleChoice} · ${text.questionTotal(attempt.questionCount)}',
            color: theme.colors.ink2,
          ),
          const SizedBox(height: 16),
          if (attempt.status == StudentAttemptStatus.inProgress) ...[
            UiText.small(
              '${text.examDeadlineLabel} · ${localExamDate(context, attempt.deadlineAt)} · ${attempt.deadlineAt.timeZoneName}',
            ),
            const SizedBox(height: 12),
            AppAction(
              wrapLabel: true,
              label: text.studentResumeExam,
              icon: UiIconKind.play,
              onPressed: () => _openExam(context),
            ),
          ] else if (attempt.resultReleased) ...[
            UiText.small(text.resultsReleased),
            AppAction(
              wrapLabel: true,
              label: text.results,
              variant: AppActionVariant.secondary,
              icon: UiIconKind.activity,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ExamResultsPage(
                    examId: attempt.examId,
                    attemptId: attempt.id,
                    examTitle: attempt.title,
                  ),
                ),
              ),
            ),
          ] else
            UiText.small(text.resultPending, color: theme.colors.ink2),
        ],
      ),
    );
  }

  Future<void> _openExam(BuildContext context) async {
    final dashboard = context.read<DashboardCubit>();
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => attempt.type == StudentExamType.descriptive
            ? DescriptiveParticipationPage(
                attemptId: attempt.id,
                examId: attempt.examId,
                title: attempt.title,
              )
            : ExamParticipationPage(
                attemptId: attempt.id,
                examId: attempt.examId,
                title: attempt.title,
                questionCount: attempt.questionCount,
                durationMinutes: attempt.deadlineAt
                    .difference(attempt.startedAt)
                    .inMinutes,
              ),
      ),
    );
    if (!dashboard.isClosed) await dashboard.load();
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
                    if (context.read<DemoCubit?>()?.state.active == true) ...[
                      const DemoPanel(),
                      const SizedBox(height: UiSpacing.sp4),
                    ] else if (!canManageExams) ...[
                      _DashboardWelcome(),
                      const SizedBox(height: UiSpacing.sp6),
                    ],
                    if (canManageExams) ...[
                      _OrganizerHeading(
                        onCreate: () async {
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
                      const SizedBox(height: UiSpacing.sp4),
                    ],
                    if (canManageExams) ...[
                      _SummaryGrid(
                        summary: summary,
                        unknownParticipants:
                            canManageExams &&
                            state.exams.any((exam) => !exam.participantsKnown),
                      ),
                      const SizedBox(height: UiSpacing.sp6),
                    ],
                    if (!canManageExams &&
                        state.exams.any(
                          (e) =>
                              e.studentStatus ==
                              StudentAttemptStatus.inProgress,
                        )) ...[
                      UiText.h3(text.resumeHeading),
                      for (final exam in state.exams)
                        if (exam.studentStatus ==
                            StudentAttemptStatus.inProgress)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: _ExamCard(
                              exam: exam,
                              canTakeExam: true,
                              bookletFileId: exam.bookletFileId,
                            ),
                          ),
                      const SizedBox(height: 16),
                    ],
                    if (canManageExams ||
                        state.exams.any(
                          (e) =>
                              e.studentStatus !=
                              StudentAttemptStatus.inProgress,
                        ))
                      UiText.h3(text.recentExams),
                    if (!canManageExams && state.exams.isEmpty)
                      UiText.body(text.studentNoAttempts),
                    if (canManageExams && state.exams.isEmpty) ...[
                      const SizedBox(height: UiSpacing.sp3),
                      UiSurface(child: UiText.body(text.noOrganizerExams)),
                    ],
                    if (state.pendingExamId != null)
                      const LinearProgressIndicator(),
                    if (canManageExams && state.errorMessage != null)
                      Text(
                        draftMessage(text, state.errorMessage!),
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    const SizedBox(height: UiSpacing.sp3),
                    LayoutBuilder(
                      builder: (context, bounds) {
                        final columns = canManageExams
                            ? (bounds.maxWidth >= 900 ? 2 : 1)
                            : wide
                            ? (bounds.maxWidth / 436).ceil()
                            : 1;
                        final width =
                            (bounds.maxWidth - 16 * (columns - 1)) / columns;
                        return Wrap(
                          spacing: 16,
                          runSpacing: wide ? 16 : 12,
                          children: [
                            for (final exam in state.exams)
                              if (exam.studentStatus !=
                                  StudentAttemptStatus.inProgress)
                                SizedBox(
                                  width: width,
                                  child: _ExamCard(
                                    exam: exam,
                                    canTakeExam:
                                        !canManageExams &&
                                        exam.status !=
                                            DashboardExamStatus.closed,
                                    bookletFileId: exam.bookletFileId,
                                    canPreviewExam: canManageExams,
                                    canViewResults:
                                        canManageExams ||
                                        exam.status ==
                                            DashboardExamStatus.closed,
                                    examRepository: examRepository,
                                  ),
                                ),
                          ],
                        );
                      },
                    ),
                    if (!canManageExams) ...[
                      const SizedBox(height: 24),
                      _SummaryGrid(
                        summary: summary,
                        unknownParticipants: false,
                      ),
                    ],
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

final class _OrganizerHeading extends StatelessWidget {
  const _OrganizerHeading({required this.onCreate});
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final heading = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        UiText.h2(text.dashboardGreeting),
        const SizedBox(height: UiSpacing.sp1),
        UiText.body(
          text.dashboardDescription,
          color: UiTheme.of(context).colors.ink2,
        ),
      ],
    );
    final action = AppAction(
      wrapLabel: true,
      label: text.createExam,
      icon: UiIconKind.plus,
      onPressed: onCreate,
    );
    return LayoutBuilder(
      builder: (context, bounds) {
        if (bounds.maxWidth < 600 ||
            MediaQuery.textScalerOf(context).scale(14) > 18) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              heading,
              const SizedBox(height: UiSpacing.sp3),
              action,
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: heading),
            const SizedBox(width: UiSpacing.sp4),
            action,
          ],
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
  const _SummaryGrid({
    required this.summary,
    required this.unknownParticipants,
  });

  final bool unknownParticipants;
  final DashboardSummary summary;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final metrics = [
      _SummaryMetric(
        label: text.totalExams,
        value: '${summary.examCount}',
        icon: UiIconKind.clipboard,
      ),
      _SummaryMetric(
        label: text.totalParticipants,
        value: unknownParticipants ? '—' : '${summary.participantCount}',
        icon: UiIconKind.team,
      ),
      _SummaryMetric(
        label: text.storageUsed,
        value: switch (summary.storageUsedPercent) {
          final int percent => '$percent%',
          null => '—',
        },
        icon: UiIconKind.upload,
      ),
    ];
    return UiSurface(
      padding: const EdgeInsets.all(UiSpacing.sp4),
      child: LayoutBuilder(
        builder: (context, bounds) {
          final horizontal =
              bounds.maxWidth >= 280 &&
              MediaQuery.textScalerOf(context).scale(14) <= 18;
          if (!horizontal) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final metric in metrics)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: UiSpacing.sp1,
                    ),
                    child: metric,
                  ),
              ],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final metric in metrics)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(
                      end: UiSpacing.sp2,
                    ),
                    child: metric,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

final class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final UiIconKind icon;

  @override
  Widget build(BuildContext context) {
    final colors = UiTheme.of(context).colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            UiIcon(kind: icon, size: 20, color: colors.primary),
            const SizedBox(width: UiSpacing.sp1),
            Flexible(child: UiText.h3(value)),
          ],
        ),
        const SizedBox(height: UiSpacing.sp1),
        UiText.small(label),
      ],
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
  });

  final DashboardExam exam;
  final String? bookletFileId;
  final bool canTakeExam;
  final bool canPreviewExam;
  final bool canViewResults;
  final ExamRepository? examRepository;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final label = switch (exam.studentStatus) {
      StudentAttemptStatus.inProgress => text.studentAttemptInProgress,
      StudentAttemptStatus.timedOut => text.studentAttemptTimedOut,
      StudentAttemptStatus.submitted => text.studentAttemptSubmitted,
      null => switch (exam.status) {
        DashboardExamStatus.draft => text.examDraft,
        DashboardExamStatus.scheduled => text.examScheduled,
        DashboardExamStatus.active => text.examActive,
        DashboardExamStatus.closed => text.examClosed,
      },
    };
    return UiSurface(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: UiSpacing.sp3,
            runSpacing: UiSpacing.sp2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              UiText.h3(exam.title),
              UiPill(
                label: label,
                tone: exam.studentStatus == StudentAttemptStatus.inProgress
                    ? UiPillTone.info
                    : _statusTone(exam.status),
              ),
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
          if (!canPreviewExam)
            UiText.small(
              '${exam.isDescriptive ? text.descriptive : text.multipleChoice} · ${text.questionTotal(exam.questionCount)} · ${text.minuteTotal(exam.durationMinutes)}',
            )
          else
            Wrap(
              spacing: 16,
              runSpacing: 6,
              children: [
                for (final item in [
                  (
                    UiIconKind.clipboard,
                    text.questionTotal(exam.questionCount),
                  ),
                  (
                    UiIconKind.team,
                    '${exam.participantsKnown ? exam.participantCount : "—"} ${text.participants}',
                  ),
                ])
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      UiIcon(
                        kind: item.$1,
                        size: 17,
                        color: UiTheme.of(context).colors.ink2,
                      ),
                      const SizedBox(width: 5),
                      Flexible(child: Text(item.$2)),
                    ],
                  ),
              ],
            ),
          if (!canPreviewExam && exam.studentResultReleased != null) ...[
            const SizedBox(height: 8),
            UiText.small(
              exam.studentResultReleased!
                  ? text.resultsReleased
                  : text.resultPending,
            ),
          ],
          if (canTakeExam ||
              (!canPreviewExam &&
                  exam.isDescriptive &&
                  exam.studentStatus == StudentAttemptStatus.submitted)) ...[
            const SizedBox(height: 18),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: AppAction(
                wrapLabel: true,
                label: switch (exam.studentStatus) {
                  StudentAttemptStatus.inProgress => text.studentResumeExam,
                  StudentAttemptStatus.timedOut ||
                  StudentAttemptStatus.submitted => text.viewAttempt,
                  _ => text.startExam,
                },
                icon: UiIconKind.play,
                onPressed: () async {
                  await Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => exam.isDescriptive
                          ? DescriptiveParticipationPage(
                              examId: exam.id,
                              title: exam.title,
                              bookletFileId: bookletFileId,
                              examOwnerId: exam.ownerId,
                            )
                          : ExamParticipationPage(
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
            const SizedBox(height: UiSpacing.sp4),
            _OrganizerActions(
              exam: exam,
              canChange: examRepository != null,
              canViewResults: canViewResults,
            ),
          ] else if (canViewResults)
            AppAction(
              wrapLabel: true,
              label: text.results,
              variant: AppActionVariant.quiet,
              icon: UiIconKind.activity,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      ExamResultsPage(examId: exam.id, examTitle: exam.title),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

final class _OrganizerActions extends StatelessWidget {
  const _OrganizerActions({
    required this.exam,
    required this.canChange,
    required this.canViewResults,
  });
  final DashboardExam exam;
  final bool canChange;
  final bool canViewResults;
  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final dashboard = context.read<DashboardCubit>();
    final busy = context.select(
      (DashboardCubit c) => c.state.pendingExamId != null,
    );
    final closed = exam.status == DashboardExamStatus.closed;
    final edit = canChange && exam.status == DashboardExamStatus.draft;
    final showResults =
        canViewResults && (closed || exam.status == DashboardExamStatus.active);
    Future<void> open(Widget page, {bool refresh = true}) async {
      await Navigator.push(
        context,
        MaterialPageRoute<void>(builder: (_) => page),
      );
      if (refresh && context.mounted) await dashboard.load();
    }

    void preview() => open(
      ExamParticipationPage(
        examId: exam.id,
        examOwnerId: exam.ownerId,
        title: exam.title,
        bookletFileId: exam.bookletFileId,
        questionCount: exam.questionCount,
        durationMinutes: exam.durationMinutes,
        isPreview: true,
        writtenPreview: exam.isDescriptive,
      ),
      refresh: false,
    );
    void results() => open(
      ExamResultsPage(
        examId: exam.id,
        examTitle: exam.title,
        written: exam.isDescriptive,
      ),
    );
    Future<void> editDraft() async {
      final draft = await dashboard.openDraft(exam);
      if (context.mounted && draft != null) {
        await open(ExamCreationPage(draft: draft));
      }
    }

    final action = closed ? text.archiveExam : text.cancelExam;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppAction(
          wrapLabel: true,
          label: edit
              ? text.demoEdit
              : showResults
              ? text.results
              : text.previewExam,
          icon: edit
              ? UiIconKind.pencil
              : showResults
              ? UiIconKind.activity
              : UiIconKind.eye,
          onPressed: busy
              ? null
              : edit
              ? editDraft
              : showResults
              ? results
              : preview,
        ),
        const SizedBox(height: UiSpacing.sp3),
        Wrap(
          spacing: UiSpacing.sp2,
          runSpacing: UiSpacing.sp2,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (edit || showResults)
              AppAction(
                wrapLabel: true,
                variant: AppActionVariant.quiet,
                onPressed: busy ? null : preview,
                label: text.previewExam,
              ),
            if (canViewResults && !showResults)
              AppAction(
                wrapLabel: true,
                variant: AppActionVariant.quiet,
                onPressed: busy ? null : results,
                label: text.results,
              ),
            if (exam.isDescriptive)
              AppAction(
                wrapLabel: true,
                variant: AppActionVariant.quiet,
                onPressed: busy
                    ? null
                    : () => open(
                        DescriptiveMarkingPage(
                          examId: exam.id,
                          title: exam.title,
                        ),
                      ),
                label: text.descriptiveMarking,
              ),
            if (canChange && exam.status != DashboardExamStatus.active)
              AppAction(
                wrapLabel: true,
                variant: AppActionVariant.danger,
                onPressed: busy
                    ? null
                    : () async {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (context) => AlertDialog(
                            scrollable: true,
                            title: Text(action),
                            content: Text(
                              '${exam.title}\n${text.lifecycleWarning}',
                            ),
                            actions: [
                              AppAction(
                                wrapLabel: true,
                                variant: AppActionVariant.quiet,
                                onPressed: () => Navigator.pop(context, false),
                                label: text.cancel,
                              ),
                              AppAction(
                                wrapLabel: true,
                                onPressed: () => Navigator.pop(context, true),
                                label: text.confirm,
                              ),
                            ],
                          ),
                        );
                        if (context.mounted && confirm == true) {
                          await dashboard.changeLifecycle(exam);
                        }
                      },
                label: action,
              ),
          ],
        ),
      ],
    );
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
    final timeWindow = examWindow(context, opensAt, closesAt);
    final status = widget.exam.status == DashboardExamStatus.closed
        ? text.examEnded
        : _now.isBefore(opensAt)
        ? text.examStartsIn(_formatRemaining(opensAt.difference(_now), text))
        : _now.isBefore(closesAt)
        ? text.examRemaining(_formatRemaining(closesAt.difference(_now), text))
        : text.examEnded;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        UiText.small(timeWindow, color: colors.ink2),
        if (widget.exam.status != DashboardExamStatus.draft) ...[
          const SizedBox(height: 3),
          UiText.small(status, color: colors.ai4),
        ],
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
            AppIconButton(
              tooltip: text.copy,
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: code));
                if (context.mounted) {
                  showAppToast(context, text.examCodeCopied);
                }
              },
              icon: UiIconKind.copy,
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
          AppAction(wrapLabel: true, label: text.retry, onPressed: onRetry),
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
