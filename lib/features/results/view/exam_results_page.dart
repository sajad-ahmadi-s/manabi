import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/widgets/app_action.dart';
import '../../../app/widgets/app_icon.dart';
import '../../authentication/cubit/authentication_cubit.dart';
import '../../authentication/models/account_role.dart';
import '../data/local_results_repository.dart';

final class ExamResultsPage extends StatefulWidget {
  const ExamResultsPage({super.key, this.examId = 'algebra-final'});

  final String examId;

  @override
  State<ExamResultsPage> createState() => _ExamResultsPageState();
}

final class _ExamResultsPageState extends State<ExamResultsPage> {
  LocalExamResult? _result;
  List<LocalExamResult> _studentResults = const [];
  bool _teacherView = false;
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    _loadResult();
  }

  Future<void> _loadResult() async {
    final session = context.read<AuthenticationCubit>().state.session;
    if (session == null) return;
    final repository = LocalResultsRepository(SharedPreferencesAsync());
    if (session.role == AccountRole.organizer) {
      final results = await repository.readForExam(
        examOwnerId: session.userId,
        examId: widget.examId,
      );
      if (mounted) {
        setState(() {
          _teacherView = true;
          _studentResults = results;
        });
      }
      return;
    }
    final result = await repository.readForOwner(
      ownerId: session.userId,
      examId: widget.examId,
    );
    if (mounted) setState(() => _result = result);
  }

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final result = _result;
    final session = context.watch<AuthenticationCubit>().state.session;
    return Scaffold(
      appBar: AppBar(title: Text(text.results)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              _ResultsHeader(result: result),
              const SizedBox(height: 24),
              if (_teacherView)
                _TeacherResultsCard(
                  results: _studentResults,
                  onFinalize: _studentResults.any((value) => !value.released)
                      ? () => _finalizeAll(context)
                      : null,
                )
              else if (result != null && !result.released)
                _PendingResultCard(
                  onFinalize: result.examOwnerId == session?.userId
                      ? () => _finalizeResult(context)
                      : null,
                )
              else ...[
                _ScoreCard(result: result),
                const SizedBox(height: 16),
                _BreakdownCard(result: result),
                const SizedBox(height: 16),
                _RankCard(result: result),
              ],
              const SizedBox(height: 24),
              AppAction(
                label: text.backToDashboard,
                icon: Icons.dashboard_outlined,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _finalizeResult(BuildContext context) async {
    final session = context.read<AuthenticationCubit>().state.session;
    if (session == null) return;
    final result = await LocalResultsRepository(
      SharedPreferencesAsync(),
    ).finalize(examOwnerId: session.userId, examId: widget.examId);
    if (result != null && mounted) setState(() => _result = result);
  }

  Future<void> _finalizeAll(BuildContext context) async {
    final session = context.read<AuthenticationCubit>().state.session;
    if (session == null) return;
    final results = await LocalResultsRepository(
      SharedPreferencesAsync(),
    ).finalizeAll(examOwnerId: session.userId, examId: widget.examId);
    if (results.isNotEmpty && mounted) {
      setState(() {
        _studentResults = [
          for (final result in _studentResults)
            results.firstWhere(
              (updated) => updated.ownerId == result.ownerId,
              orElse: () => result,
            ),
        ];
      });
    }
  }
}

final class _TeacherResultsCard extends StatelessWidget {
  const _TeacherResultsCard({required this.results, required this.onFinalize});

  final List<LocalExamResult> results;
  final VoidCallback? onFinalize;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    if (results.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(text.resultPendingDescription),
        ),
      );
    }
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(text.results, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            ...results.map(
              (result) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.person_outline),
                title: Text(result.ownerId),
                subtitle: Text(
                  '${result.correct} ${text.correctAnswers} · '
                  '${result.wrong} ${text.wrongAnswers} · '
                  '${result.unanswered} ${text.unanswered}',
                ),
                trailing: Text(
                  '${result.percentage.toStringAsFixed(1)}٪',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ),
            if (onFinalize != null) ...[
              const SizedBox(height: 12),
              AppAction(
                label: text.finalizeResults,
                icon: Icons.lock_open_rounded,
                onPressed: onFinalize,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

final class _PendingResultCard extends StatelessWidget {
  const _PendingResultCard({required this.onFinalize});

  final VoidCallback? onFinalize;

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
              label: text.finalizeResults,
              icon: Icons.lock_open_rounded,
              onPressed: onFinalize,
            ),
          ],
        ),
      ),
    );
  }
}

final class _ResultsHeader extends StatelessWidget {
  const _ResultsHeader({required this.result});

  final LocalExamResult? result;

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
        Text(text.demoExamName),
        const SizedBox(height: 12),
        Row(
          children: [
            AppIcon(
              kind: AppIconKind.checkCirc,
              size: 18,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: 8),
            Text(
              result != null && !result!.released
                  ? text.resultPending
                  : text.resultsReleased,
            ),
          ],
        ),
      ],
    );
  }
}

final class _ScoreCard extends StatelessWidget {
  const _ScoreCard({required this.result});

  final LocalExamResult? result;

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
                    result == null
                        ? '17.5 / 20'
                        : '${result!.score.toStringAsFixed(1)} / ${result!.maxScore.toStringAsFixed(0)}',
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      color: colors.onPrimaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    result == null
                        ? text.scorePercentage
                        : '${result!.percentage.toStringAsFixed(1)}٪',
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

  final LocalExamResult? result;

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
              value: '${result?.correct ?? 18}',
              color: Colors.green,
            ),
            _BreakdownRow(
              label: text.wrongAnswers,
              value: '${result?.wrong ?? 2}',
              color: Colors.red,
            ),
            _BreakdownRow(
              label: text.unanswered,
              value: '${result?.unanswered ?? 0}',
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
  Widget build(BuildContext context) {
    return Padding(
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
}

final class _RankCard extends StatelessWidget {
  const _RankCard({required this.result});

  final LocalExamResult? result;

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
          result == null ? '۴' : '۱',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
      ),
    );
  }
}
