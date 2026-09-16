import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ui_kit/ui_kit.dart';

import 'package:azmoon_saz/app/l10n/app_localizations.dart';
import 'package:azmoon_saz/app/widgets/app_back_button.dart';
import 'package:azmoon_saz/features/authentication/cubit/authentication_cubit.dart';
import 'package:azmoon_saz/features/authentication/models/account_role.dart';
import 'package:azmoon_saz/features/authentication/view/access_denied_page.dart';
import 'package:azmoon_saz/features/results/cubit/results_cubit.dart';
import 'package:azmoon_saz/features/results/data/results_repository.dart';
import 'package:azmoon_saz/features/results/data/export_opener.dart';
import 'package:azmoon_saz/features/results/models/organizer_exam_results.dart';
import 'package:azmoon_saz/features/results/models/result_entry.dart';

final class ExamResultsPage extends StatelessWidget {
  const ExamResultsPage({
    super.key,
    required this.examId,
    this.attemptId,
    this.examTitle,
  });

  final String examId;
  final String? attemptId;
  final String? examTitle;

  @override
  Widget build(BuildContext context) {
    final session = context.watch<AuthenticationCubit>().state.session;
    if (session == null) return const AccessDeniedPage();
    final isOrganizer = session.role == AccountRole.organizer;
    return BlocProvider(
      create: (context) {
        final cubit = ResultsCubit(context.read<ResultsRepository>());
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
          isOrganizer: isOrganizer,
          onRetry: () => _reload(context),
          onRelease: () => context.read<ResultsCubit>().release(
            organizerId: sessionId,
            examId: examId,
          ),
          onExport: isOrganizer && state.organizerResults != null
              ? () => _export(context, examId, sessionId)
              : null,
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

  Future<void> _export(
    BuildContext context,
    String examId,
    String organizerId,
  ) async {
    final text = AppLocalizations.of(context)!;
    final format = await showModalBottomSheet<String>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final option in [
              ('csv', text.exportCsv),
              ('xlsx', text.exportExcel),
              ('pdf', text.exportPdf),
            ])
              ListTile(
                title: Text(option.$2),
                onTap: () => Navigator.of(sheetContext).pop(option.$1),
              ),
          ],
        ),
      ),
    );
    if (!context.mounted || format == null) return;
    try {
      final bytes = await context.read<ResultsRepository>().exportForOrganizer(
        organizerId: organizerId,
        examId: examId,
        format: format,
      );
      final opened = await openCsvBytes(
        bytes,
        fileName: 'exam-results-$examId.$format',
      );
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(opened ? text.exportReady : text.exportFailed)),
      );
    } on ResultsFailure {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(text.exportFailed)));
    }
  }
}

final class _ResultsScaffold extends StatelessWidget {
  const _ResultsScaffold({
    required this.state,
    required this.examTitle,
    required this.isOrganizer,
    required this.onRetry,
    required this.onRelease,
    required this.onExport,
  });

  final ResultsState state;
  final String? examTitle;
  final bool isOrganizer;
  final VoidCallback onRetry;
  final VoidCallback onRelease;
  final VoidCallback? onExport;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final organizerResults = state.organizerResults;
    final studentResult = state.studentResult;
    final title =
        organizerResults?.examTitle ??
        studentResult?.examTitle ??
        examTitle ??
        '';
    final theme = UiTheme.of(context);
    return Scaffold(
      backgroundColor: theme.colors.cream0,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: const AppBackButton(),
        backgroundColor: theme.colors.cream0,
        surfaceTintColor: const Color(0x00000000),
        title: UiText.h2(text.results),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              24,
              24,
              24,
              24 + MediaQuery.viewPaddingOf(context).bottom,
            ),
            children: [
              _ResultsHeader(
                title: title.isEmpty ? text.demoExamName : title,
                released:
                    organizerResults?.released ??
                    studentResult?.released ??
                    false,
              ),
              if (state.errorCode != null) ...[
                const SizedBox(height: 16),
                _InlineError(
                  message: _messageFor(
                    text,
                    state.errorCode,
                    isOrganizer: isOrganizer,
                  ),
                  onRetry: onRetry,
                ),
              ],
              const SizedBox(height: 24),
              if (isOrganizer && organizerResults != null)
                _OrganizerResultsCard(
                  results: organizerResults,
                  isReleasing: state.isReleasing,
                  onRelease: organizerResults.released ? null : onRelease,
                  onExport: onExport,
                )
              else if (studentResult != null && !studentResult.released)
                _PendingResultCard(onRefresh: onRetry)
              else if (studentResult?.result case final ResultEntry result) ...[
                _ScoreCard(result: result),
                const SizedBox(height: 16),
                _BreakdownCard(result: result),
                const SizedBox(height: 16),
                _RankCard(result: result),
              ],
              const SizedBox(height: 24),
              UiAction.primary(
                label: text.backToDashboard,
                leadingIcon: UiIconKind.home,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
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
      title: UiText.h2(AppLocalizations.of(context)!.results),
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
      title: UiText.h2(AppLocalizations.of(context)!.results),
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

final class _ResultsHeader extends StatelessWidget {
  const _ResultsHeader({required this.title, required this.released});

  final String title;
  final bool released;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        UiText.h1(text.resultsTitle, textAlign: TextAlign.center),
        const SizedBox(height: 8),
        UiText.h2(title, textAlign: TextAlign.center, maxLines: 2),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const UiIcon(kind: UiIconKind.checkCircle, size: 18),
            const SizedBox(width: 8),
            UiText.body(released ? text.resultsReleased : text.resultPending),
          ],
        ),
      ],
    );
  }
}

final class _OrganizerResultsCard extends StatelessWidget {
  const _OrganizerResultsCard({
    required this.results,
    required this.isReleasing,
    required this.onRelease,
    required this.onExport,
  });

  final OrganizerExamResults results;
  final bool isReleasing;
  final VoidCallback? onRelease;
  final VoidCallback? onExport;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    return UiSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          UiText.h2(text.results),
          const SizedBox(height: 12),
          if (results.attempts.isEmpty)
            UiText.body(text.resultPendingDescription)
          else
            ...results.attempts.map(
              (result) => UiSurface(
                variant: UiSurfaceVariant.row,
                child: Row(
                  children: [
                    UiText.h3('${result.rank}'),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          UiText.body(result.studentDisplayName),
                          UiText.small(
                            '${result.correctCount} ${text.correctAnswers} · '
                            '${result.wrongCount} ${text.wrongAnswers} · '
                            '${result.unansweredCount} ${text.unanswered}',
                          ),
                        ],
                      ),
                    ),
                    UiText.h3('${result.percentage.toStringAsFixed(1)}٪'),
                  ],
                ),
              ),
            ),
          if (onRelease != null) ...[
            const SizedBox(height: 12),
            UiAction.primary(
              label: text.finalizeResults,
              leadingIcon: UiIconKind.lock,
              isLoading: isReleasing,
              onPressed: onRelease,
            ),
          ],
          if (onExport != null) ...[
            const SizedBox(height: 12),
            UiAction.secondary(
              label: text.exportResults,
              leadingIcon: UiIconKind.download,
              onPressed: onExport,
            ),
          ],
        ],
      ),
    );
  }
}

final class _PendingResultCard extends StatelessWidget {
  const _PendingResultCard({required this.onRefresh});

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
              label: text.retry,
              leadingIcon: UiIconKind.refresh,
              onPressed: onRefresh,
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
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            UiText.small(text.finalScore, color: theme.colors.ink2),
            const SizedBox(height: 8),
            Directionality(
              textDirection: TextDirection.ltr,
              child: UiText.h1(
                '${result.score.toStringAsFixed(2)}/${result.maxScore.toStringAsFixed(0)}',
                color: theme.colors.ink0,
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 14),
            UiText.h2(
              '${result.percentage.toStringAsFixed(1)}٪',
              color: theme.colors.ai4,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            _ScoreStars(result: result),
          ],
        ),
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
    final ratio = result.maxScore <= 0
        ? 0.0
        : (result.score / result.maxScore).clamp(0.0, 1.0);
    final filledStars = (ratio * 5).round();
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
              size: 26,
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
            UiText.display('${result.rank}', color: colors.ink0),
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
          TextButton(
            onPressed: onRetry,
            child: Text(AppLocalizations.of(context)!.retry),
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
  'results_unavailable' => text.examCodeUnavailable,
  _ => text.networkUnavailable,
};
