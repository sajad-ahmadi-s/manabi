import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/widgets/app_action.dart';
import '../../../app/widgets/app_icon.dart';
import '../../../app/widgets/app_pressable.dart';
import '../../../app/widgets/app_select.dart';
import '../../../app/widgets/app_surface.dart';
import '../../authentication/cubit/authentication_cubit.dart';
import '../../authentication/models/account_role.dart';
import '../../authentication/view/access_denied_page.dart';
import '../cubit/exam_creation_cubit.dart';
import '../data/exam_repository.dart';
import '../models/exam_creation_type.dart';
import 'exam_content_page.dart';
import 'exam_review_page.dart';
import 'exam_schedule_page.dart';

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
    return Scaffold(
      appBar: AppBar(title: Text(text.createExam)),
      body: LayoutBuilder(
        builder: (context, constraints) => Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView(
              padding: EdgeInsets.all(constraints.maxWidth >= 600 ? 32 : 20),
              children: [
                Text(
                  text.examBasics,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  text.examBasicsDescription,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 28),
                _ExamTitleField(),
                const SizedBox(height: 16),
                const _ExamTypeField(),
                const SizedBox(height: 16),
                Text(
                  text.examConfiguration,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(text.examConfigurationDescription),
                const SizedBox(height: 12),
                const _ExamNumbersRow(),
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
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: AppAction(
                    label: text.saveDraft,
                    icon: Icons.check_rounded,
                    onPressed: () async {
                      try {
                        await context.read<ExamCreationCubit>().saveDraft();
                        if (context.mounted) _showSavedMessage(context);
                      } on ExamDraftFailure catch (error) {
                        if (context.mounted) _showDraftError(context, error);
                      }
                    },
                  ),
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
    final colors = Theme.of(context).colorScheme;
    return AppPressable(
      onTap: onTap,
      variant: AppPressableVariant.surface,
      semanticLabel: text.contentSetup,
      child: AppSurface(
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: colors.tertiaryContainer,
              child: AppIcon(
                kind: AppIconKind.doc,
                color: colors.onTertiaryContainer,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    text.contentSetup,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(text.contentSetupDescription),
                ],
              ),
            ),
            const AppIcon(kind: AppIconKind.left),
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
    final colors = Theme.of(context).colorScheme;
    return AppPressable(
      onTap: onTap,
      variant: AppPressableVariant.surface,
      semanticLabel: text.reviewAndPublish,
      child: AppSurface(
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: colors.primaryContainer,
              child: AppIcon(
                kind: AppIconKind.checkCirc,
                color: colors.onPrimaryContainer,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    text.reviewAndPublish,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(text.reviewAndPublishDescription),
                ],
              ),
            ),
            const AppIcon(kind: AppIconKind.left),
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
    final colors = Theme.of(context).colorScheme;
    return TextField(
      onChanged: context.read<ExamCreationCubit>().setTitle,
      textInputAction: TextInputAction.next,
      decoration: InputDecoration(
        labelText: text.examTitle,
        hintText: text.examTitleHint,
        hintStyle: TextStyle(
          color: colors.onSurfaceVariant.withValues(alpha: .58),
        ),
        contentPadding: const EdgeInsetsDirectional.fromSTEB(20, 16, 20, 16),
      ),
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
      builder: (context, state) => AppSelect<ExamCreationType>(
        label: text.examType,
        value: state.type,
        options: [
          AppSelectOption(
            value: ExamCreationType.multipleChoice,
            label: text.multipleChoice,
          ),
          AppSelectOption(
            value: ExamCreationType.descriptive,
            label: text.descriptive,
          ),
        ],
        onChanged: context.read<ExamCreationCubit>().setType,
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
        final questionField = TextField(
          onChanged: context.read<ExamCreationCubit>().setQuestionCount,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: text.questionCount,
            suffixText: text.questions,
            contentPadding: const EdgeInsetsDirectional.fromSTEB(
              18,
              15,
              18,
              15,
            ),
          ),
        );
        final durationField = TextField(
          onChanged: context.read<ExamCreationCubit>().setDuration,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: text.duration,
            suffixText: text.minutes,
            contentPadding: const EdgeInsetsDirectional.fromSTEB(
              18,
              15,
              18,
              15,
            ),
          ),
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

final class _ScheduleCard extends StatelessWidget {
  const _ScheduleCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    return AppPressable(
      onTap: onTap,
      variant: AppPressableVariant.surface,
      semanticLabel: text.schedule,
      child: AppSurface(
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: colors.secondaryContainer,
              child: AppIcon(
                kind: AppIconKind.calendar,
                color: colors.onSecondaryContainer,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    text.schedule,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(text.scheduleDescription),
                ],
              ),
            ),
            const AppIcon(kind: AppIconKind.left),
          ],
        ),
      ),
    );
  }
}
