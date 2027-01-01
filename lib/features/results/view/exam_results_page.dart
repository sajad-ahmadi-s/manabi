import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ui_kit/ui_kit.dart';

import 'package:manabi/app/l10n/app_localizations.dart';
import 'package:manabi/app/widgets/app_back_button.dart';
import 'package:manabi/features/authentication/cubit/authentication_cubit.dart';
import 'package:manabi/features/authentication/models/account_role.dart';
import 'package:manabi/features/authentication/view/access_denied_page.dart';
import 'package:manabi/features/results/cubit/results_cubit.dart';
import 'package:manabi/features/results/data/results_repository.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:manabi/features/descriptive_marking/data/descriptive_mark_repository.dart';
import 'package:manabi/features/results/logic/result_display.dart';
import 'package:manabi/features/results/models/organizer_exam_results.dart';
import 'package:manabi/features/results/models/result_entry.dart';

final class ExamResultsPage extends StatelessWidget {
  const ExamResultsPage({
    super.key,
    required this.examId,
    this.attemptId,
    this.written = false,
    this.examTitle,
  });

  final String examId;
  final bool written;
  final String? attemptId;
  final String? examTitle;

  @override
  Widget build(BuildContext context) {
    final session = context.watch<AuthenticationCubit>().state.session;
    if (session == null) return const AccessDeniedPage();
    final isOrganizer = session.role == AccountRole.organizer;
    return BlocProvider(
      key: ValueKey((session.userId, session.role, examId, attemptId)),
      create: (context) {
        final cubit = ResultsCubit(
          context.read<ResultsRepository>(),
          writtenMarks: written && isOrganizer
              ? context.read<DescriptiveMarkRepository?>()
              : null,
        );
        if (isOrganizer) {
          cubit.loadOrganizer(organizerId: session.userId, examId: examId);
        } else {
          cubit.loadStudent(
            studentId: session.userId,
            examId: examId,
            attemptId: attemptId,
          );
        }
        return cubit;
      },
      child: _ResultsView(
        examId: examId,
        attemptId: attemptId,
        examTitle: examTitle,
        sessionId: session.userId,
        isOrganizer: isOrganizer,
      ),
    );
  }
}

final class _ResultsView extends StatelessWidget {
  const _ResultsView({
    required this.examId,
    required this.attemptId,
    required this.examTitle,
    required this.sessionId,
    required this.isOrganizer,
  });

  final String examId;
  final String? attemptId;
  final String? examTitle;
  final String sessionId;
  final bool isOrganizer;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ResultsCubit, ResultsState>(
      builder: (context, state) {
        final loading =
            state.status == ResultsStatus.loading &&
            state.organizerResults == null &&
            state.studentResult == null;
        if (loading) return const _ResultsLoadingPage();
        if (state.status == ResultsStatus.error &&
            state.organizerResults == null &&
            state.studentResult == null) {
          return _ResultsErrorPage(
            message: _messageFor(
              AppLocalizations.of(context)!,
              state.errorCode,
              isOrganizer: isOrganizer,
            ),
            onRetry: () => _reload(context),
          );
        }
        return _ResultsScaffold(
          state: state,
          examTitle: examTitle,
          sessionId: sessionId,
          onRetry: () => _reload(context),
        );
      },
    );
  }

  void _reload(BuildContext context) {
    final cubit = context.read<ResultsCubit>();
    if (isOrganizer) {
      cubit.loadOrganizer(organizerId: sessionId, examId: examId);
      return;
    }
    cubit.loadStudent(
      studentId: sessionId,
      examId: examId,
      attemptId: attemptId,
    );
  }
}

final class _ResultsScaffold extends StatelessWidget {
  const _ResultsScaffold({
    required this.state,
    required this.examTitle,
    required this.onRetry,
    required this.sessionId,
  });
  final ResultsState state;
  final String? examTitle;
  final VoidCallback onRetry;
  final String sessionId;
  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final organizer = state.organizerResults;
    final student = state.studentResult;
    final title = [
      organizer?.examTitle,
      student?.examTitle,
      examTitle,
    ].whereType<String>().where((v) => v.trim().isNotEmpty).firstOrNull;
    final released = organizer?.released ?? student?.released ?? false;
    return Scaffold(
      backgroundColor: UiTheme.of(context).colors.cream0,
      appBar: AppBar(leading: const AppBackButton(), title: Text(text.results)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: organizer == null ? 720 : 1140,
            ),
            child: ListView(
              padding: EdgeInsets.all(
                MediaQuery.sizeOf(context).width >= 700 ? 28 : 16,
              ),
              children: [
                UiText.h2(title ?? text.resultsTitle),
                if (released)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: UiText.small(
                      text.resultsReleased,
                      color: UiTheme.of(context).colors.success,
                    ),
                  ),
                const SizedBox(height: 20),
                if (organizer != null) ...[
                  if (state.errorCode != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: _InlineError(
                        message: text.releaseRejected,
                        onRetry: onRetry,
                      ),
                    ),
                  _OrganizerActions(
                    sessionId: sessionId,
                    results: organizer,
                    state: state,
                  ),
                  if (organizer.attempts.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    _RankedResults(results: organizer),
                  ],
                ] else if (student != null && !student.released)
                  _PendingResultCard(onRefresh: onRetry, refreshing: state.busy)
                else if (student?.result case final ResultEntry entry) ...[
                  _ScoreCard(result: entry),
                  const SizedBox(height: 16),
                  if (entry.hasQuestionCounts) ...[
                    _BreakdownCard(result: entry),
                    const SizedBox(height: 16),
                  ],
                  _RankCard(result: entry),
                ],
                const SizedBox(height: 20),
                UiAction.secondary(
                  label: text.backToDashboard,
                  leadingIcon: UiIconKind.home,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

final class _OrganizerActions extends StatelessWidget {
  const _OrganizerActions({
    required this.sessionId,
    required this.results,
    required this.state,
  });
  final String sessionId;
  final OrganizerExamResults results;
  final ResultsState state;

  Future<void> _release(BuildContext context) async {
    final text = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        scrollable: true,
        title: Text(text.finalizeResults),
        content: Text(text.releaseWarning),
        actions: [
          UiAction.quiet(
            onPressed: () => Navigator.pop(dialog, false),
            label: text.cancel,
          ),
          UiAction.primary(
            onPressed: () => Navigator.pop(dialog, true),
            label: text.confirm,
          ),
        ],
      ),
    );
    if (context.mounted && confirmed == true) {
      await context.read<ResultsCubit>().release(
        organizerId: sessionId,
        examId: results.examId,
      );
    }
  }

  Future<void> _export(BuildContext context) async {
    final cubit = context.read<ResultsCubit>();
    final format = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      isScrollControlled: true,
      constraints: const BoxConstraints(maxWidth: 500),
      builder: (_) => _ExportSheet(enabled: cubit.supportsExport),
    );
    if (context.mounted && format != null) {
      await cubit.export(organizerId: sessionId, format: format);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final cubit = context.read<ResultsCubit>();
    if (results.attempts.isEmpty) {
      return UiSurface(child: UiText.body(text.noResultsYet));
    }
    return UiSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!results.released && state.errorCode == null) ...[
            UiText.h3(
              state.isReleasing ? text.releasingResults : text.readyToRelease,
            ),
            const SizedBox(height: 8),
            UiText.body(text.releaseWarning),
            const SizedBox(height: 16),
          ],
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              if (!results.released && state.errorCode == null)
                UiAction.primary(
                  label: text.finalizeResults,
                  leadingIcon: UiIconKind.lock,
                  isLoading: state.isReleasing,
                  onPressed: state.busy ? null : () => _release(context),
                ),
              UiAction.secondary(
                label: text.exportResults,
                leadingIcon: UiIconKind.download,
                onPressed: state.busy ? null : () => _export(context),
              ),
            ],
          ),
          if (state.exportStatus != ExportStatus.idle)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Semantics(
                liveRegion: true,
                child: switch (state.exportStatus) {
                  ExportStatus.failed => _InlineError(
                    message: text.exportFailed,
                    onRetry: () => cubit.export(
                      organizerId: sessionId,
                      format: state.exportFormat!,
                    ),
                  ),
                  ExportStatus.unsupported => Text(text.exportUnsupported),
                  ExportStatus.exporting => Column(
                    children: [
                      Text(text.exportInProgress),
                      const LinearProgressIndicator(),
                    ],
                  ),
                  _ => Text(kIsWeb ? text.exportStarted : text.exportReady),
                },
              ),
            ),
        ],
      ),
    );
  }
}

final class _ExportSheet extends StatelessWidget {
  const _ExportSheet({required this.enabled});
  final bool enabled;
  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            UiText.h2(text.exportResults),
            const SizedBox(height: 8),
            UiText.body(
              enabled ? text.exportFormatPrompt : text.exportUnavailable,
            ),
            const SizedBox(height: 12),
            for (final format in resultFormats)
              ListTile(
                contentPadding: EdgeInsets.zero,
                enabled: enabled,
                leading: const Icon(Icons.insert_drive_file_outlined),
                title: Text(switch (format) {
                  'csv' => text.exportCsv,
                  'xlsx' => '${text.exportExcel} (XLSX)',
                  _ => text.exportPdf,
                }),
                trailing: const Icon(Icons.download_rounded),
                onTap: enabled ? () => Navigator.pop(context, format) : null,
              ),
            UiAction.quiet(
              label: text.cancel,
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }
}

final class _RankedResults extends StatelessWidget {
  const _RankedResults({required this.results});
  final OrganizerExamResults results;
  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final entries = results.attempts;
    final counts = entries.any((entry) => entry.hasQuestionCounts);
    final labels = [
      text.rank,
      text.participant,
      text.finalScore,
      text.resultPercentage,
      if (counts) text.answerBreakdown,
    ];
    return LayoutBuilder(
      builder: (context, bounds) {
        if (bounds.maxWidth <
            MediaQuery.textScalerOf(context).scale(counts ? 820 : 630)) {
          return Column(
            children: [
              for (final entry in entries)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: UiSurface(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        UiText.h3(entry.studentDisplayName),
                        const SizedBox(height: 8),
                        for (final (label, value) in [
                          (text.rank, '${entry.rank}'),
                          (
                            text.finalScore,
                            scoreLabel(entry.score, entry.maxScore),
                          ),
                          (
                            text.resultPercentage,
                            '${entry.percentage.toStringAsFixed(1)}%',
                          ),
                        ])
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              children: [
                                Expanded(child: UiText.body(label)),
                                Flexible(
                                  child: Text(
                                    value,
                                    textDirection: TextDirection.ltr,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        if (entry.hasQuestionCounts)
                          UiText.small(_counts(text, entry)),
                      ],
                    ),
                  ),
                ),
            ],
          );
        }
        return UiSurface(
          child: Table(
            defaultVerticalAlignment: TableCellVerticalAlignment.middle,
            border: TableBorder(
              horizontalInside: BorderSide(
                color: Theme.of(context).dividerColor,
              ),
            ),
            columnWidths: {
              0: const FlexColumnWidth(.7),
              1: const FlexColumnWidth(1.6),
              if (counts) 4: const FlexColumnWidth(1.8),
            },
            children: [
              TableRow(
                children: [
                  for (final label in labels)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 6,
                      ),
                      child: Semantics(
                        header: true,
                        child: UiText.small(label),
                      ),
                    ),
                ],
              ),
              for (final entry in entries)
                TableRow(
                  children: [
                    for (final cell in [
                      Text('${entry.rank}'),
                      UiText.body(entry.studentDisplayName),
                      Text(
                        scoreLabel(entry.score, entry.maxScore),
                        textDirection: TextDirection.ltr,
                      ),
                      Text(
                        '${entry.percentage.toStringAsFixed(1)}%',
                        textDirection: TextDirection.ltr,
                      ),
                      if (counts)
                        UiText.small(
                          entry.hasQuestionCounts ? _counts(text, entry) : '',
                        ),
                    ])
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 16,
                          horizontal: 6,
                        ),
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: cell,
                        ),
                      ),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }

  String _counts(AppLocalizations t, ResultEntry e) =>
      '${e.correctCount} ${t.correctAnswers} · ${e.wrongCount} ${t.wrongAnswers} · ${e.unansweredCount} ${t.unanswered}';
}

final class _ResultsLoadingPage extends StatelessWidget {
  const _ResultsLoadingPage();

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: UiTheme.of(context).colors.cream0,
    appBar: AppBar(
      automaticallyImplyLeading: false,
      leading: const AppBackButton(),
      backgroundColor: UiTheme.of(context).colors.cream0,
      surfaceTintColor: const Color(0x00000000),
      title: Text(AppLocalizations.of(context)!.results),
    ),
    body: const Center(child: UiProgressRing(value: 0, size: 48)),
  );
}

final class _ResultsErrorPage extends StatelessWidget {
  const _ResultsErrorPage({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: UiTheme.of(context).colors.cream0,
    appBar: AppBar(
      automaticallyImplyLeading: false,
      leading: const AppBackButton(),
      backgroundColor: UiTheme.of(context).colors.cream0,
      surfaceTintColor: const Color(0x00000000),
      title: Text(AppLocalizations.of(context)!.results),
    ),
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            UiText.body(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            UiAction.primary(
              label: AppLocalizations.of(context)!.retry,
              leadingIcon: UiIconKind.refresh,
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    ),
  );
}

final class _PendingResultCard extends StatelessWidget {
  const _PendingResultCard({required this.onRefresh, required this.refreshing});
  final bool refreshing;

  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    return UiSurface(
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            UiText.h2(text.resultPending),
            const SizedBox(height: 8),
            UiText.body(text.resultPendingDescription),
            const SizedBox(height: 20),
            UiAction.secondary(
              label: text.refreshResults,
              isLoading: refreshing,
              leadingIcon: UiIconKind.refresh,
              onPressed: refreshing ? null : onRefresh,
            ),
          ],
        ),
      ),
    );
  }
}

final class _ScoreCard extends StatelessWidget {
  const _ScoreCard({required this.result});

  final ResultEntry result;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final theme = UiTheme.of(context);
    return UiSurface(
      padding: const EdgeInsets.symmetric(
        horizontal: UiSpacing.sp6,
        vertical: UiSpacing.sp6,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          UiText.small(text.finalScore, color: theme.colors.ink2),
          const SizedBox(height: UiSpacing.sp2),
          Directionality(
            textDirection: TextDirection.ltr,
            child: UiText.h1(
              scoreLabel(result.score, result.maxScore),
              color: theme.colors.ink0,
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: UiSpacing.sp2),
          Directionality(
            textDirection: TextDirection.ltr,
            child: UiText.h2(
              '${result.percentage.toStringAsFixed(1)}%',
              color: theme.colors.primary,
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: UiSpacing.sp3),
          LinearProgressIndicator(
            value: (result.percentage / 100).clamp(0.0, 1.0),
            color: theme.colors.primary,
            backgroundColor: theme.colors.creamShadow,
          ),
          const SizedBox(height: UiSpacing.sp3),
          ExcludeSemantics(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: _ScoreStars(result: result),
            ),
          ),
        ],
      ),
    );
  }
}

final class _ScoreStars extends StatelessWidget {
  const _ScoreStars({required this.result});

  final ResultEntry result;

  @override
  Widget build(BuildContext context) {
    final colors = UiTheme.of(context).colors;
    final filledStars = scoreStars(result.score, result.maxScore);
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(
          5,
          (index) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: Icon(
              index < filledStars
                  ? Icons.star_rounded
                  : Icons.star_border_rounded,
              size: 18,
              color: index < filledStars ? colors.gold : colors.ink3,
            ),
          ),
        ),
      ),
    );
  }
}

final class _BreakdownCard extends StatelessWidget {
  const _BreakdownCard({required this.result});

  final ResultEntry result;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final colors = UiTheme.of(context).colors;
    return UiSurface(
      padding: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            UiText.h3(text.answerBreakdown),
            const SizedBox(height: 18),
            _BreakdownRow(
              label: text.correctAnswers,
              value: '${result.correctCount}',
              color: colors.success,
            ),
            _BreakdownRow(
              label: text.wrongAnswers,
              value: '${result.wrongCount}',
              color: colors.terracotta,
            ),
            _BreakdownRow(
              label: text.unanswered,
              value: '${result.unansweredCount}',
              color: colors.ink3,
            ),
          ],
        ),
      ),
    );
  }
}

final class _BreakdownRow extends StatelessWidget {
  const _BreakdownRow({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 10),
        Expanded(child: UiText.body(label)),
        UiText.h3(value),
      ],
    ),
  );
}

final class _RankCard extends StatelessWidget {
  const _RankCard({required this.result});

  final ResultEntry result;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final colors = UiTheme.of(context).colors;
    return UiSurface(
      padding: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            UiIcon(kind: UiIconKind.team, color: colors.ai4, size: 28),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  UiText.h3(text.rank),
                  const SizedBox(height: 4),
                  UiText.small(text.rankDescription),
                ],
              ),
            ),
            UiText.h1('${result.rank}', color: colors.ink0),
          ],
        ),
      ),
    );
  }
}

final class _InlineError extends StatelessWidget {
  const _InlineError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Card(
    color: Theme.of(context).colorScheme.errorContainer,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded),
          const SizedBox(width: 12),
          Expanded(child: Text(message)),
          UiAction.quiet(
            onPressed: onRetry,
            label: AppLocalizations.of(context)!.retry,
          ),
        ],
      ),
    ),
  );
}

String _messageFor(
  AppLocalizations text,
  String? code, {
  required bool isOrganizer,
}) => switch (code) {
  'results_not_ready' =>
    isOrganizer ? text.organizerResultsNotReady : text.resultPendingDescription,
  'results_unmarked' => text.unmarkedResults,
  'results_unavailable' => text.privateResultUnavailable,
  _ => text.networkUnavailable,
};
