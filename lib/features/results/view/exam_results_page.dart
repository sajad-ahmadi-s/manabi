import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/widgets/app_action.dart';
import '../../../app/widgets/app_back_button.dart';
import '../../../app/widgets/app_icon.dart';
import '../../authentication/cubit/authentication_cubit.dart';
import '../../authentication/models/account_role.dart';
import '../../authentication/view/access_denied_page.dart';
import '../cubit/results_cubit.dart';
import '../data/results_repository.dart';
import '../models/organizer_exam_results.dart';
import '../models/result_entry.dart';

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
    required this.isOrganizer,
    required this.onRetry,
    required this.onRelease,
  });

  final ResultsState state;
  final String? examTitle;
  final bool isOrganizer;
  final VoidCallback onRetry;
  final VoidCallback onRelease;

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
            padding: const EdgeInsets.all(24),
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
                  message: _messageFor(text, state.errorCode),
                  onRetry: onRetry,
                ),
              ],
              const SizedBox(height: 24),
              if (isOrganizer && organizerResults != null)
                _OrganizerResultsCard(
                  results: organizerResults,
                  isReleasing: state.isReleasing,
                  onRelease: organizerResults.released ? null : onRelease,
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
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          text.resultsTitle,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 8),
        Text(title),
        const SizedBox(height: 12),
        Row(
          children: [
            AppIcon(
              kind: AppIconKind.checkCirc,
              size: 18,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: 8),
            Text(released ? text.resultsReleased : text.resultPending),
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
  });

  final OrganizerExamResults results;
  final bool isReleasing;
  final VoidCallback? onRelease;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(text.results, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            if (results.attempts.isEmpty)
              Text(text.resultPendingDescription)
            else
              ...results.attempts.map(
                (result) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(child: Text('${result.rank}')),
                  title: Text(result.studentDisplayName),
                  subtitle: Text(
                    '${result.correctCount} ${text.correctAnswers} · '
                    '${result.wrongCount} ${text.wrongAnswers} · '
                    '${result.unansweredCount} ${text.unanswered}',
                  ),
                  trailing: Text(
                    '${result.percentage.toStringAsFixed(1)}٪',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ),
            if (onRelease != null) ...[
              const SizedBox(height: 12),
              AppAction(
                label: text.finalizeResults,
                icon: Icons.lock_open_rounded,
                isLoading: isReleasing,
                onPressed: onRelease,
              ),
            ],
          ],
        ),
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
    final colors = Theme.of(context).colorScheme;
    return Card(
      color: colors.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              text.resultPending,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(text.resultPendingDescription),
            const SizedBox(height: 20),
            AppAction(
              label: text.retry,
              icon: Icons.refresh_rounded,
              variant: AppActionVariant.secondary,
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
    final colors = Theme.of(context).colorScheme;
    return Card(
      color: colors.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    text.finalScore,
                    style: TextStyle(color: colors.onPrimaryContainer),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${result.score.toStringAsFixed(2)} / ${result.maxScore.toStringAsFixed(0)}',
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      color: colors.onPrimaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${result.percentage.toStringAsFixed(1)}٪',
                    style: TextStyle(color: colors.onPrimaryContainer),
                  ),
                ],
              ),
            ),
            CircleAvatar(
              radius: 38,
              backgroundColor: colors.surface,
              child: AppIcon(
                kind: AppIconKind.star,
                size: 34,
                color: colors.primary,
              ),
            ),
          ],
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
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              text.answerBreakdown,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 18),
            _BreakdownRow(
              label: text.correctAnswers,
              value: '${result.correctCount}',
              color: Colors.green,
            ),
            _BreakdownRow(
              label: text.wrongAnswers,
              value: '${result.wrongCount}',
              color: Colors.red,
            ),
            _BreakdownRow(
              label: text.unanswered,
              value: '${result.unansweredCount}',
              color: Colors.grey,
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
        Expanded(child: Text(label)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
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
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          backgroundColor: colors.secondaryContainer,
          child: AppIcon(
            kind: AppIconKind.team,
            color: colors.onSecondaryContainer,
          ),
        ),
        title: Text(text.rank),
        subtitle: Text(text.rankDescription),
        trailing: Text(
          '${result.rank}',
          style: Theme.of(context).textTheme.headlineSmall,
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

String _messageFor(AppLocalizations text, String? code) => switch (code) {
  'results_not_ready' => text.resultPendingDescription,
  'results_unavailable' => text.examCodeUnavailable,
  _ => text.networkUnavailable,
};
