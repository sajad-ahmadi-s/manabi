import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/widgets/app_action.dart';
import '../../../app/widgets/app_back_button.dart';
import '../../../app/widgets/app_icon.dart';
import '../../exam_participation/view/exam_participation_page.dart';
import '../../descriptive_participation/view/descriptive_participation_page.dart';
import '../cubit/exam_creation_cubit.dart';
import '../data/exam_repository.dart';
import '../../results/view/exam_results_page.dart';
import '../models/exam_creation_type.dart';

final class ExamReviewPage extends StatelessWidget {
  const ExamReviewPage({
    super.key,
    required this.examId,
    required this.title,
    required this.type,
    required this.questionCount,
    required this.durationMinutes,
  });

  final String examId;
  final String title;
  final ExamCreationType type;
  final int questionCount;
  final int durationMinutes;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: const AppBackButton(),
        title: Text(text.reviewAndPublish),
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
              _ExamSummaryCard(
                title: title,
                type: type,
                questionCount: questionCount,
                durationMinutes: durationMinutes,
              ),
              const SizedBox(height: 28),
              AppAction(
                label: text.publishExam,
                icon: Icons.rocket_launch_rounded,
                onPressed: () async {
                  try {
                    await context.read<ExamCreationCubit>().publish();
                    if (context.mounted) {
                      Navigator.of(context).popUntil((route) => route.isFirst);
                    }
                  } on ExamDraftFailure catch (error) {
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text(error.code)));
                  }
                },
              ),
              const SizedBox(height: 12),
              AppAction(
                label: text.previewExam,
                variant: AppActionVariant.secondary,
                icon: Icons.visibility_outlined,
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ExamParticipationPage(
                      examId: examId,
                      questionCount: questionCount,
                      durationMinutes: durationMinutes,
                      isPreview: true,
                    ),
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
                    builder: (_) => ExamResultsPage(examId: examId),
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
  const _ExamSummaryCard({
    required this.title,
    required this.type,
    required this.questionCount,
    required this.durationMinutes,
  });

  final String title;
  final ExamCreationType type;
  final int questionCount;
  final int durationMinutes;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final typeLabel = switch (type) {
      ExamCreationType.multipleChoice => text.multipleChoice,
      ExamCreationType.descriptive => text.descriptive,
    };
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _SummaryLine(label: text.examTitle, value: title),
            _SummaryLine(label: text.examType, value: typeLabel),
            _SummaryLine(
              label: text.questionCount,
              value: '$questionCount ${text.questions}',
            ),
            _SummaryLine(
              label: text.duration,
              value: '$durationMinutes ${text.minutes}',
            ),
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
