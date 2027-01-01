import 'package:manabi/features/exam_creation/widgets/authoring_header.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ui_kit/ui_kit.dart';

import 'package:manabi/app/l10n/app_localizations.dart';
import 'package:manabi/app/widgets/app_back_button.dart';
import 'package:manabi/app/widgets/app_action.dart';
import 'package:manabi/features/exam_creation/cubit/exam_creation_cubit.dart';
import 'package:manabi/features/exam_creation/data/exam_repository.dart';
import 'package:manabi/features/exam_creation/models/exam_creation_type.dart';
import 'package:manabi/features/exam_creation/widgets/authoring_summary.dart';

final class ExamContentPage extends StatelessWidget {
  const ExamContentPage({
    super.key,
    required this.examId,
    required this.questionCount,
  });
  final String examId;
  final int questionCount;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final cubit = context.watch<ExamCreationCubit>();
    final state = cubit.state;
    final objective = state.type == ExamCreationType.multipleChoice;
    final answers = state.answers;
    final attached = state.bookletFileId != null;
    final colors = UiTheme.of(context).colors;
    final error = Theme.of(context).colorScheme.error;
    return PopScope(
      canPop: !state.busy,
      child: Scaffold(
        appBar: AppBar(
          leading: const AppBackButton(),
          title: Text(text.contentSetup),
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 860),
              child: CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.all(UiSpacing.sp4),
                    sliver: SliverList.list(
                      children: [
                        AuthoringHeader(
                          section: text.contentSetup,
                          position: 3,
                        ),
                        const SizedBox(height: UiSpacing.sp4),
                        UiSurface(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              UiText.h3(text.questionBooklet),
                              const SizedBox(height: UiSpacing.sp2),
                              UiText.body(
                                state.uploading
                                    ? text.uploading
                                    : attached
                                    ? state.bookletName ?? text.attachedUnknown
                                    : text.bookletMissing,
                                color: colors.ink2,
                              ),
                              if (state.uploadError case final code?)
                                Text(switch (code) {
                                  'file_too_large' => text.fileTooLarge,
                                  'storage_quota_exceeded' =>
                                    text.storageQuotaExceeded,
                                  'file_transfer_failed' =>
                                    text.networkUnavailable,
                                  'file_access_denied' => text.bookletDenied,
                                  _ => text.invalidPdf,
                                }, style: TextStyle(color: error)),
                              const SizedBox(height: UiSpacing.sp3),
                              UiAction.secondary(
                                onPressed: state.busy
                                    ? null
                                    : cubit.uploadBooklet,
                                leadingIcon: UiIconKind.upload,
                                label: attached
                                    ? text.replacePdf
                                    : text.uploadBooklet,
                              ),
                            ],
                          ),
                        ),
                        if (state.busy) const LinearProgressIndicator(),
                        if (objective) ...[
                          const SizedBox(height: UiSpacing.sp6),
                          UiText.h2(
                            '${text.answerKey} · ${state.answered ?? "—"} / $questionCount',
                          ),
                          UiText.body(
                            text.answerKeyDescription,
                            color: colors.ink2,
                          ),
                          if (answers != null && questionCount > 0) ...[
                            const SizedBox(height: UiSpacing.sp2),
                            LinearProgressIndicator(
                              value: (state.answered ?? 0) / questionCount,
                            ),
                            const SizedBox(height: UiSpacing.sp2),
                          ],
                          if (state.keyError != null) ...[
                            Text(
                              text.keyUnavailable,
                              style: TextStyle(color: error),
                            ),
                            UiAction.quiet(
                              onPressed: state.busy ? null : cubit.loadContent,
                              label: text.retry,
                            ),
                          ],
                        ],
                      ],
                    ),
                  ),
                  if (objective && answers != null)
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: UiSpacing.sp4,
                      ),
                      sliver: SliverList.builder(
                        itemCount: questionCount,
                        itemBuilder: (context, index) => _AnswerRow(
                          question: index + 1,
                          selectedOption: answers[index + 1],
                          onChanged: cubit.selectAnswer,
                          optionLabels: [
                            text.optionA,
                            text.optionB,
                            text.optionC,
                            text.optionD,
                          ],
                        ),
                      ),
                    ),
                  SliverPadding(
                    padding: const EdgeInsets.all(UiSpacing.sp4),
                    sliver: SliverList.list(
                      children: [
                        if (state.saveError case final code?)
                          Text(
                            draftMessage(text, code),
                            style: TextStyle(color: error),
                          ),
                        AppAction(
                          label: text.saveContent,
                          isLoading: state.saving,
                          onPressed:
                              state.busy || (objective && answers == null)
                              ? null
                              : () async {
                                  try {
                                    await cubit.saveDraft();
                                  } on ExamDraftFailure {
                                    return;
                                  }
                                  if (context.mounted) {
                                    Navigator.of(context).pop();
                                  }
                                },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

final class _AnswerRow extends StatelessWidget {
  const _AnswerRow({
    required this.question,
    required this.selectedOption,
    required this.onChanged,
    required this.optionLabels,
  });

  final int question;
  final int? selectedOption;
  final void Function(int question, int option) onChanged;
  final List<String> optionLabels;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(width: 48, child: UiText.h3('$question')),
          Expanded(
            child: UiSegmentedChoice(
              filled: true,
              height: 56,
              value: (selectedOption ?? -1).toString(),
              options: [
                for (var option = 0; option < optionLabels.length; option++)
                  UiSegmentedChoiceOption(
                    value: option.toString(),
                    label: optionLabels[option],
                  ),
              ],
              onChanged: (value) => onChanged(question, int.parse(value)),
            ),
          ),
        ],
      ),
    );
  }
}
