import 'package:flutter/material.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/widgets/app_action.dart';
import '../../../app/widgets/app_icon.dart';
import '../../exam_participation/view/exam_participation_page.dart';
import '../../descriptive_participation/view/descriptive_participation_page.dart';
import '../../results/view/exam_results_page.dart';

final class ExamReviewPage extends StatelessWidget {
  const ExamReviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(text.reviewAndPublish),
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const AppIcon(kind: AppIconKind.right),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              _ReviewHeader(),
              const SizedBox(height: 24),
              _ReadinessCard(),
              const SizedBox(height: 24),
              _ExamSummaryCard(),
              const SizedBox(height: 28),
              AppAction(
                label: text.publishExam,
                icon: Icons.rocket_launch_rounded,
                onPressed: () => _showDemoMessage(context),
              ),
              const SizedBox(height: 12),
              AppAction(
                label: text.previewExam,
                variant: AppActionVariant.secondary,
                icon: Icons.visibility_outlined,
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const ExamParticipationPage(),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              AppAction(
                label: text.previewResults,
                variant: AppActionVariant.quiet,
                icon: Icons.assessment_outlined,
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const ExamResultsPage(),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              AppAction(
                label: text.previewDescriptive,
                variant: AppActionVariant.quiet,
                icon: Icons.image_outlined,
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const DescriptiveParticipationPage(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDemoMessage(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(text.publishDemoMessage)));
  }
}

final class _ReviewHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          text.reviewTitle,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 8),
        Text(text.reviewDescription),
      ],
    );
  }
}

final class _ReadinessCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              text.readyToPublish,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            _ReadinessRow(label: text.examDetailsReady, colors: colors),
            _ReadinessRow(label: text.scheduleReady, colors: colors),
            _ReadinessRow(label: text.bookletReady, colors: colors),
            _ReadinessRow(label: text.answerKeyReady, colors: colors),
          ],
        ),
      ),
    );
  }
}

final class _ReadinessRow extends StatelessWidget {
  const _ReadinessRow({required this.label, required this.colors});

  final String label;
  final ColorScheme colors;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          AppIcon(kind: AppIconKind.checkCirc, color: colors.primary),
          const SizedBox(width: 10),
          Text(label),
        ],
      ),
    );
  }
}

final class _ExamSummaryCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _SummaryLine(label: text.examTitle, value: text.demoExamName),
            _SummaryLine(label: text.examType, value: text.multipleChoice),
            _SummaryLine(
              label: text.questionCount,
              value: '20 ${text.questions}',
            ),
            _SummaryLine(label: text.duration, value: '60 ${text.minutes}'),
          ],
        ),
      ),
    );
  }
}

final class _SummaryLine extends StatelessWidget {
  const _SummaryLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
