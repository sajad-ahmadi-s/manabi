import 'package:manabi/features/exam_creation/widgets/authoring_header.dart';
import 'package:manabi/app/widgets/app_toast.dart';
import 'package:manabi/app/widgets/app_action.dart';
import 'package:manabi/features/exam_creation/logic/authoring.dart';
import 'package:manabi/features/exam_creation/data/local_file_storage_repository.dart';
import 'package:manabi/features/exam_creation/data/local_answer_key_repository.dart';
import 'package:manabi/features/exam_creation/widgets/authoring_summary.dart';
import 'package:manabi/features/exam_creation/models/exam_draft.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ui_kit/ui_kit.dart';

import 'package:manabi/app/l10n/app_localizations.dart';
import 'package:manabi/app/widgets/app_back_button.dart';
import 'package:manabi/features/authentication/cubit/authentication_cubit.dart';
import 'package:manabi/features/authentication/models/account_role.dart';
import 'package:manabi/features/authentication/view/access_denied_page.dart';
import 'package:manabi/features/exam_creation/cubit/exam_creation_cubit.dart';
import 'package:manabi/features/exam_creation/data/exam_repository.dart';
import 'package:manabi/features/exam_creation/models/exam_creation_type.dart';
import 'package:manabi/features/exam_creation/view/exam_content_page.dart';
import 'package:manabi/features/exam_creation/view/exam_review_page.dart';
import 'package:manabi/features/exam_creation/view/exam_schedule_page.dart';

final class ExamCreationPage extends StatelessWidget {
  const ExamCreationPage({super.key, this.draft});
  final ExamDraft? draft;

  @override
  Widget build(BuildContext context) {
    final session = context.watch<AuthenticationCubit>().state.session;
    if (session == null ||
        !session.role.canManageExams ||
        (draft != null &&
            (draft!.ownerId != session.userId || draft!.published))) {
      return const AccessDeniedPage();
    }
    return BlocProvider(
      create: (_) => ExamCreationCubit(
        context.read<ExamRepository>(),
        session.userId,
        draft: draft,
        keys: context.read<AnswerKeyRepository>(),
        files: context.read<FileStorageRepository>(),
      )..loadContent(),
      child: const _ExamCreationView(),
    );
  }
}

final class _ExamCreationView extends StatelessWidget {
  const _ExamCreationView();

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final state = context.watch<ExamCreationCubit>().state;
    final cubit = context.read<ExamCreationCubit>();
    return PopScope(
      canPop: !state.busy,
      child: Scaffold(
        appBar: AppBar(
          leading: const AppBackButton(),
          title: Text(state.isPersisted ? text.demoEdit : text.createExam),
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 820),
              child: ListView(
                padding: EdgeInsets.all(
                  MediaQuery.sizeOf(context).width >= 600
                      ? UiSpacing.sp8
                      : UiSpacing.sp4,
                ),
                children: [
                  SizedBox(
                    height: 4,
                    child: state.busy ? const LinearProgressIndicator() : null,
                  ),
                  AuthoringHeader(section: text.examBasics, position: 1),
                  const SizedBox(height: UiSpacing.sp4),
                  AbsorbPointer(
                    absorbing: state.busy,
                    child: UiSurface(
                      padding: const EdgeInsets.all(UiSpacing.sp4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _ExamTitleField(),
                          const SizedBox(height: UiSpacing.sp4),
                          const _ExamTypeField(),
                          const SizedBox(height: UiSpacing.sp4),
                          const _ExamNumbersRow(),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: UiSpacing.sp4),
                  AbsorbPointer(
                    absorbing: state.busy,
                    child: state.type == ExamCreationType.multipleChoice
                        ? const _ScoringOptionsCard()
                        : const SizedBox.shrink(),
                  ),
                  const SizedBox(height: UiSpacing.sp6),
                  AuthoringStep(
                    label: text.schedule,
                    icon: UiIconKind.calendar,
                    summary: examWindow(context, state.opensAt, state.closesAt),
                    onTap: state.busy
                        ? null
                        : () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => BlocProvider.value(
                                value: cubit,
                                child: const ExamSchedulePage(),
                              ),
                            ),
                          ),
                  ),
                  const SizedBox(height: UiSpacing.sp3),
                  AuthoringStep(
                    label: text.contentSetup,
                    icon: UiIconKind.upload,
                    summary: contentSummary(text, state),
                    onTap: state.busy
                        ? null
                        : () => _save(context, content: true),
                  ),
                  const SizedBox(height: UiSpacing.sp3),
                  AuthoringStep(
                    label: text.reviewAndPublish,
                    icon: UiIconKind.clipboard,
                    summary:
                        '${state.type == ExamCreationType.multipleChoice ? text.multipleChoice : text.descriptive} · ${text.questionTotal(state.questionCount)} · ${text.minuteTotal(state.durationMinutes)}',
                    onTap: state.busy
                        ? null
                        : () => _save(context, review: true),
                  ),
                  if (state.keyError != null)
                    UiAction.quiet(
                      onPressed: state.busy ? null : cubit.loadContent,
                      label: '${text.keyUnavailable} ${text.retry}',
                    ),
                  if (state.saveError case final code?)
                    Text(
                      draftMessage(text, code),
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  const SizedBox(height: UiSpacing.sp5),
                  AppAction(
                    label: text.saveDraft,
                    icon: UiIconKind.check,
                    isLoading: state.saving,
                    onPressed: state.busy ? null : () => _save(context),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _save(
    BuildContext context, {
    bool content = false,
    bool review = false,
  }) async {
    FocusScope.of(context).unfocus();
    final cubit = context.read<ExamCreationCubit>();
    try {
      final removal = cubit.state.removesAnswers;
      if (removal) {
        final text = AppLocalizations.of(context)!;
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (dialog) => AlertDialog(
            content: Text(
              cubit.state.type == ExamCreationType.descriptive
                  ? text.removeWrittenKey
                  : text.trimKey,
            ),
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
        if (!context.mounted || confirmed != true) return;
      }
      await cubit.saveDraft(confirmRemoval: removal);
    } on ExamDraftFailure {
      // The form displays the failure and the individual invalid fields.
      return;
    }
    if (!context.mounted) return;
    final state = cubit.state;
    if (!content && !review) {
      showAppToast(context, AppLocalizations.of(context)!.draftSavedLocally);
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider.value(
          value: cubit,
          child: content
              ? ExamContentPage(
                  examId: state.id,
                  questionCount: state.questionCount,
                )
              : ExamReviewPage(
                  examId: state.id,
                  title: state.title,
                  type: state.type,
                  questionCount: state.questionCount,
                  durationMinutes: state.durationMinutes,
                  bookletFileId: state.bookletFileId,
                ),
        ),
      ),
    );
  }
}

final class _ExamTitleField extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final state = context.watch<ExamCreationCubit>().state;
    return UiTextEntry(
      initialValue: state.title,
      error: state.showErrors && !validTitle(state.title)
          ? text.invalidTitle
          : null,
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
      builder: (context, state) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          UiText.small(text.examType),
          const SizedBox(height: UiSpacing.sp2),
          UiSegmentedChoice(
            height: 56,
            filled: true,
            value: state.type.name,
            options: [
              UiSegmentedChoiceOption(
                value: ExamCreationType.multipleChoice.name,
                label: text.multipleChoice,
              ),
              UiSegmentedChoiceOption(
                value: ExamCreationType.descriptive.name,
                label: text.descriptive,
              ),
            ],
            onChanged: (v) => context.read<ExamCreationCubit>().setType(
              ExamCreationType.values.byName(v),
            ),
          ),
        ],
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
        final state = context.watch<ExamCreationCubit>().state;
        final questionField = UiTextEntry(
          initialValue: state.questionCount.toString(),
          error: state.showErrors && !validCount(state.questionCount)
              ? text.invalidCount
              : null,
          label: text.questionCount,
          onChanged: context.read<ExamCreationCubit>().setQuestionCount,
          keyboardType: TextInputType.number,
        );
        final durationField = UiTextEntry(
          initialValue: state.durationMinutes.toString(),
          error: state.showErrors && !validDuration(state.durationMinutes)
              ? text.positiveNumber
              : null,
          label: '${text.duration} (${text.minutes})',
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
        final negativeValue = negativeMarkPresetName(
          state.negativeMarkNumerator,
          state.negativeMarkDenominator,
        );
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
                  error: state.showErrors && state.practiceAttemptLimit <= 0
                      ? text.positiveNumber
                      : null,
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
