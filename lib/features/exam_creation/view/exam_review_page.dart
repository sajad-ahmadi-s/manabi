import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ui_kit/ui_kit.dart';

import 'package:azmoon_saz/app/l10n/app_localizations.dart';
import 'package:azmoon_saz/app/widgets/app_back_button.dart';
import 'package:azmoon_saz/features/exam_participation/view/exam_participation_page.dart';
import 'package:azmoon_saz/features/descriptive_participation/view/descriptive_participation_page.dart';
import 'package:azmoon_saz/features/exam_creation/cubit/exam_creation_cubit.dart';
import 'package:azmoon_saz/features/exam_creation/data/exam_repository.dart';
import 'package:azmoon_saz/features/results/view/exam_results_page.dart';
import 'package:azmoon_saz/features/exam_creation/models/exam_creation_type.dart';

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
            padding: EdgeInsets.fromLTRB(
              24,
              24,
              24,
              24 + MediaQuery.viewPaddingOf(context).bottom,
            ),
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
              UiAction.primary(
                label: text.publishExam,
                leadingIcon: UiIconKind.rocket,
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
              UiAction.secondary(
                label: text.previewExam,
                leadingIcon: UiIconKind.eye,
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ExamParticipationPage(
                      examId: examId,
                      title: title,
                      questionCount: questionCount,
                      durationMinutes: durationMinutes,
                      isPreview: true,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              UiAction.quiet(
                label: text.previewResults,
                leadingIcon: UiIconKind.activity,
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ExamResultsPage(examId: examId),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              UiAction.quiet(
                label: text.previewDescriptive,
                leadingIcon: UiIconKind.image,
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
        UiText.h1(text.reviewTitle),
        const SizedBox(height: 8),
        UiText.body(text.reviewDescription),
      ],
    );
  }
}

final class _ReadinessCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    return UiSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          UiText.h3(text.readyToPublish),
          const SizedBox(height: 16),
          _ReadinessRow(label: text.examDetailsReady),
          _ReadinessRow(label: text.scheduleReady),
          _ReadinessRow(label: text.bookletReady),
          _ReadinessRow(label: text.answerKeyReady),
        ],
      ),
    );
  }
}

final class _ReadinessRow extends StatelessWidget {
  const _ReadinessRow({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          const UiIcon(kind: UiIconKind.checkCircle, size: 20),
          const SizedBox(width: 10),
          UiText.body(label),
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
    return UiSurface(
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
          Expanded(child: UiText.body(label)),
          UiText.h3(value),
        ],
      ),
    );
  }
}
