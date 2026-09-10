import 'package:flutter/material.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/widgets/app_action.dart';
import '../../../app/widgets/app_icon.dart';

final class ExamResultsPage extends StatelessWidget {
  const ExamResultsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(text.results),
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const AppIcon(kind: AppIconKind.right),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              _ResultsHeader(),
              const SizedBox(height: 24),
              const _ScoreCard(),
              const SizedBox(height: 16),
              const _BreakdownCard(),
              const SizedBox(height: 16),
              const _RankCard(),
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
}

final class _ResultsHeader extends StatelessWidget {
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
            Text(text.resultsReleased),
          ],
        ),
      ],
    );
  }
}

final class _ScoreCard extends StatelessWidget {
  const _ScoreCard();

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
                    '17.5 / 20',
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      color: colors.onPrimaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    text.scorePercentage,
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
  const _BreakdownCard();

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
              value: '18',
              color: Colors.green,
            ),
            _BreakdownRow(
              label: text.wrongAnswers,
              value: '2',
              color: Colors.red,
            ),
            _BreakdownRow(
              label: text.unanswered,
              value: '0',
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
  const _RankCard();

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
        trailing: Text('۴', style: Theme.of(context).textTheme.headlineSmall),
      ),
    );
  }
}
