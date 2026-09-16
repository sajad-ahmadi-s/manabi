import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ui_kit/ui_kit.dart';

import 'package:azmoon_saz/app/l10n/app_localizations.dart';
import 'package:azmoon_saz/app/widgets/app_back_button.dart';
import 'package:azmoon_saz/features/authentication/cubit/authentication_cubit.dart';
import 'package:azmoon_saz/features/authentication/models/account_role.dart';
import 'package:azmoon_saz/features/authentication/view/access_denied_page.dart';
import 'package:azmoon_saz/features/exam_creation/cubit/exam_creation_cubit.dart';
import 'package:azmoon_saz/features/exam_creation/data/exam_repository.dart';
import 'package:azmoon_saz/features/exam_creation/models/exam_creation_type.dart';
import 'package:azmoon_saz/features/exam_creation/view/exam_content_page.dart';
import 'package:azmoon_saz/features/exam_creation/view/exam_review_page.dart';
import 'package:azmoon_saz/features/exam_creation/view/exam_schedule_page.dart';

final class ExamCreationPage extends StatelessWidget {
  const ExamCreationPage({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.read<AuthenticationCubit>().state.session;
    if (session == null || !session.role.canManageExams) {
      return const AccessDeniedPage();
    }
    return BlocProvider(
      create: (_) =>
          ExamCreationCubit(context.read<ExamRepository>(), session.userId),
      child: const _ExamCreationView(),
    );
  }
}

final class _ExamCreationView extends StatelessWidget {
  const _ExamCreationView();

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final theme = UiTheme.of(context);
    return Scaffold(
      backgroundColor: theme.colors.cream0,
      appBar: AppBar(
        backgroundColor: theme.colors.cream0,
        surfaceTintColor: const Color(0x00000000),
        automaticallyImplyLeading: false,
        leading: const AppBackButton(),
        title: UiText.h2(text.createExam),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) => Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                constraints.maxWidth >= 600 ? 32 : 20,
                constraints.maxWidth >= 600 ? 32 : 20,
                constraints.maxWidth >= 600 ? 32 : 20,
                (constraints.maxWidth >= 600 ? 32 : 20) +
                    MediaQuery.viewPaddingOf(context).bottom,
              ),
              children: [
                UiText.h1(text.examBasics),
                const SizedBox(height: 8),
                UiText.body(text.examBasicsDescription),
                const SizedBox(height: 28),
                _ExamTitleField(),
                const SizedBox(height: 16),
                const _ExamTypeField(),
                const SizedBox(height: 16),
                UiText.h3(text.examConfiguration),
                const SizedBox(height: 4),
                UiText.body(text.examConfigurationDescription),
                const SizedBox(height: 12),
                const _ExamNumbersRow(),
                const SizedBox(height: 20),
                const _ScoringOptionsCard(),
                const SizedBox(height: 28),
                _ScheduleCard(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => BlocProvider.value(
                        value: context.read<ExamCreationCubit>(),
                        child: const ExamSchedulePage(),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                _ContentCard(
                  onTap: () async {
                    final cubit = context.read<ExamCreationCubit>();
                    try {
                      await cubit.saveDraft();
                    } on ExamDraftFailure catch (error) {
                      if (context.mounted) _showDraftError(context, error);
                      return;
                    }
                    if (!context.mounted) return;
                    final state = cubit.state;
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => BlocProvider.value(
                          value: cubit,
                          child: ExamContentPage(
                            examId: state.id,
                            questionCount: state.questionCount,
                          ),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 28),
                _ReviewCard(
                  onTap: () async {
                    final cubit = context.read<ExamCreationCubit>();
                    try {
                      await cubit.saveDraft();
                    } on ExamDraftFailure catch (error) {
                      if (context.mounted) _showDraftError(context, error);
                      return;
                    }
                    if (!context.mounted) return;
                    final state = cubit.state;
                    await Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => BlocProvider.value(
                          value: cubit,
                          child: ExamReviewPage(
                            examId: state.id,
                            title: state.title,
                            type: state.type,
                            questionCount: state.questionCount,
                            durationMinutes: state.durationMinutes,
                          ),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 28),
                UiAction.primary(
                  label: text.saveDraft,
                  leadingIcon: UiIconKind.check,
                  onPressed: () async {
                    try {
                      await context.read<ExamCreationCubit>().saveDraft();
                      if (context.mounted) _showSavedMessage(context);
                    } on ExamDraftFailure catch (error) {
                      if (context.mounted) _showDraftError(context, error);
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showSavedMessage(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(text.draftSavedLocally)));
  }

  void _showDraftError(BuildContext context, ExamDraftFailure error) {
    final text = AppLocalizations.of(context)!;
    final message = error.code == 'exam_quota_exceeded'
        ? text.examQuotaExceeded
        : error.code == 'exam_remote_failure'
        ? text.networkUnavailable
        : text.invalidExamDraft;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}

final class _ContentCard extends StatelessWidget {
  const _ContentCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    return UiPressable(
      onTap: onTap,
      variant: UiPressableVariant.surface,
      semanticLabel: text.contentSetup,
      child: UiSurface(
        child: Row(
          children: [
            const UiIcon(kind: UiIconKind.doc, size: 24),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  UiText.h3(text.contentSetup),
                  const SizedBox(height: 4),
                  UiText.body(text.contentSetupDescription),
                ],
              ),
            ),
            const UiIcon(kind: UiIconKind.left),
          ],
        ),
      ),
    );
  }
}

final class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    return UiPressable(
      onTap: onTap,
      variant: UiPressableVariant.surface,
      semanticLabel: text.reviewAndPublish,
      child: UiSurface(
        child: Row(
          children: [
            const UiIcon(kind: UiIconKind.checkCircle, size: 24),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  UiText.h3(text.reviewAndPublish),
                  const SizedBox(height: 4),
                  UiText.body(text.reviewAndPublishDescription),
                ],
              ),
            ),
            const UiIcon(kind: UiIconKind.left),
          ],
        ),
      ),
    );
  }
}

final class _ExamTitleField extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    return UiTextEntry(
      label: text.examTitle,
      placeholder: text.examTitleHint,
      onChanged: context.read<ExamCreationCubit>().setTitle,
      textInputAction: TextInputAction.next,
    );
  }
}

final class _ExamTypeField extends StatelessWidget {
  const _ExamTypeField();

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    return BlocBuilder<ExamCreationCubit, ExamCreationState>(
      buildWhen: (previous, current) => previous.type != current.type,
      builder: (context, state) => UiSelect(
        label: text.examType,
        value: state.type.name,
        options: [
          UiSelectOption(
            value: ExamCreationType.multipleChoice.name,
            label: text.multipleChoice,
          ),
          UiSelectOption(
            value: ExamCreationType.descriptive.name,
            label: text.descriptive,
          ),
        ],
        onChanged: (value) => context.read<ExamCreationCubit>().setType(
          ExamCreationType.values.byName(value),
        ),
      ),
    );
  }
}

final class _ExamNumbersRow extends StatelessWidget {
  const _ExamNumbersRow();

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    return LayoutBuilder(
      builder: (context, constraints) {
        final questionField = UiTextEntry(
          label: text.questionCount,
          suffix: UiText.caption(text.questions),
          onChanged: context.read<ExamCreationCubit>().setQuestionCount,
          keyboardType: TextInputType.number,
        );
        final durationField = UiTextEntry(
          label: text.duration,
          suffix: UiText.caption(text.minutes),
          onChanged: context.read<ExamCreationCubit>().setDuration,
          keyboardType: TextInputType.number,
        );
        if (constraints.maxWidth < 520) {
          return Column(
            children: [
              questionField,
              const SizedBox(height: 12),
              durationField,
            ],
          );
        }
        return Row(
          children: [
            Expanded(child: questionField),
            const SizedBox(width: 12),
            Expanded(child: durationField),
          ],
        );
      },
    );
  }
}

final class _ScoringOptionsCard extends StatelessWidget {
  const _ScoringOptionsCard();

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    return BlocBuilder<ExamCreationCubit, ExamCreationState>(
      builder: (context, state) {
        final negativeValue = switch ((
          state.negativeMarkNumerator,
          state.negativeMarkDenominator,
        )) {
          (1, 4) => 'quarter',
          (1, 3) => 'third',
          (1, 2) => 'half',
          _ => 'none',
        };
        return UiSurface(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              UiText.h3(text.scoringOptions),
              const SizedBox(height: 14),
              UiSelect(
                value: negativeValue,
                label: text.negativeMarking,
                options: [
                  UiSelectOption(value: 'none', label: text.noNegativeMarking),
                  UiSelectOption(value: 'quarter', label: text.negativeQuarter),
                  UiSelectOption(value: 'third', label: text.negativeThird),
                  UiSelectOption(value: 'half', label: text.negativeHalf),
                ],
                onChanged: context
                    .read<ExamCreationCubit>()
                    .setNegativeMarkPreset,
              ),
              const SizedBox(height: 18),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        UiText.body(text.practiceMode),
                        const SizedBox(height: 4),
                        UiText.small(text.practiceModeDescription),
                      ],
                    ),
                  ),
                  UiToggle(
                    value: state.practiceEnabled,
                    onChanged: context
                        .read<ExamCreationCubit>()
                        .setPracticeEnabled,
                  ),
                ],
              ),
              if (state.practiceEnabled) ...[
                const SizedBox(height: 14),
                UiTextEntry(
                  label: text.practiceAttemptLimit,
                  initialValue: state.practiceAttemptLimit == 0
                      ? ''
                      : state.practiceAttemptLimit.toString(),
                  placeholder: '2',
                  keyboardType: TextInputType.number,
                  onChanged: context
                      .read<ExamCreationCubit>()
                      .setPracticeAttemptLimit,
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

final class _ScheduleCard extends StatelessWidget {
  const _ScheduleCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    return UiPressable(
      onTap: onTap,
      variant: UiPressableVariant.surface,
      semanticLabel: text.schedule,
      child: UiSurface(
        child: Row(
          children: [
            const UiIcon(kind: UiIconKind.calendar, size: 24),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  UiText.h3(text.schedule),
                  const SizedBox(height: 4),
                  UiText.body(text.scheduleDescription),
                ],
              ),
            ),
            const UiIcon(kind: UiIconKind.left),
          ],
        ),
      ),
    );
  }
}
