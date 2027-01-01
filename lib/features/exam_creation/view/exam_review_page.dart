import 'package:manabi/features/exam_creation/widgets/authoring_header.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ui_kit/ui_kit.dart';

import 'package:manabi/app/l10n/app_localizations.dart';
import 'package:manabi/app/widgets/app_back_button.dart';
import 'package:manabi/features/exam_participation/view/exam_participation_page.dart';
import 'package:manabi/features/exam_creation/cubit/exam_creation_cubit.dart';
import 'package:manabi/features/exam_creation/data/exam_repository.dart';
import 'package:manabi/app/widgets/app_action.dart';
import 'package:manabi/features/exam_creation/widgets/authoring_summary.dart';
import 'package:manabi/features/exam_creation/view/exam_schedule_page.dart';
import 'package:manabi/features/exam_creation/view/exam_content_page.dart';
import 'package:manabi/features/results/view/exam_results_page.dart';
import 'package:manabi/features/exam_creation/models/exam_creation_type.dart';

final class ExamReviewPage extends StatelessWidget {
  const ExamReviewPage({
    super.key,
    required this.examId,
    required this.title,
    required this.type,
    this.bookletFileId,
    required this.questionCount,
    required this.durationMinutes,
  });

  final String examId;
  final String title;
  final ExamCreationType type;
  final String? bookletFileId;
  final int questionCount;
  final int durationMinutes;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final cubit = context.watch<ExamCreationCubit?>();
    final state = cubit?.state;
    final objective = type == ExamCreationType.multipleChoice;
    final file = state?.bookletFileId ?? bookletFileId;
    final busy = state?.busy ?? false;
    final colors = UiTheme.of(context).colors;
    return PopScope(
      canPop: !busy,
      child: Scaffold(
        appBar: AppBar(
          leading: const AppBackButton(),
          title: Text(text.reviewAndPublish),
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 780),
              child: ListView(
                padding: const EdgeInsets.all(UiSpacing.sp4),
                children: [
                  AuthoringHeader(section: text.reviewAndPublish, position: 4),
                  const SizedBox(height: UiSpacing.sp3),
                  UiText.h3(title),
                  const SizedBox(height: UiSpacing.sp4),
                  AuthoringStep(
                    label: text.examBasics,
                    icon: UiIconKind.clipboard,
                    summary:
                        '${objective ? text.multipleChoice : text.descriptive} · ${text.questionTotal(questionCount)} · ${text.minuteTotal(durationMinutes)}',
                    onTap: busy || cubit == null
                        ? null
                        : () => Navigator.pop(context),
                  ),
                  if (state != null && cubit != null) ...[
                    const SizedBox(height: UiSpacing.sp3),
                    AuthoringStep(
                      label: text.schedule,
                      icon: UiIconKind.calendar,
                      summary: examWindow(
                        context,
                        state.opensAt,
                        state.closesAt,
                      ),
                      onTap: busy
                          ? null
                          : () => Navigator.push(
                              context,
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
                      onTap: busy
                          ? null
                          : () => Navigator.push(
                              context,
                              MaterialPageRoute<void>(
                                builder: (_) => BlocProvider.value(
                                  value: cubit,
                                  child: ExamContentPage(
                                    examId: examId,
                                    questionCount: questionCount,
                                  ),
                                ),
                              ),
                            ),
                    ),
                    const SizedBox(height: UiSpacing.sp4),
                    UiSurface(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          UiText.h3(text.scoringOptions),
                          const SizedBox(height: UiSpacing.sp2),
                          if (objective)
                            UiText.body(
                              '${text.negativeMarking} · ${state.negativeMarkNumerator == 0 ? text.noNegativeMarking : "${state.negativeMarkNumerator}/${state.negativeMarkDenominator}"}',
                            ),
                          UiText.body(
                            state.practiceEnabled
                                ? '${text.practiceAttemptLimit} · ${state.practiceAttemptLimit}'
                                : text.practiceOff,
                          ),
                          if (!state.opensAt.isAfter(DateTime.now()))
                            UiText.body(
                              text.futureSchedule,
                              color: colors.terracotta,
                            ),
                          if (objective && state.answered != questionCount)
                            UiText.body(
                              state.answers == null
                                  ? text.keyUnavailable
                                  : text.keyIncomplete,
                              color: colors.terracotta,
                            ),
                          if (state.saveError case final code?)
                            UiText.body(
                              draftMessage(text, code),
                              color: colors.terracotta,
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: UiSpacing.sp4),
                    AppAction(
                      label: text.publishExam,
                      icon: UiIconKind.rocket,
                      isLoading: state.publishing,
                      onPressed: busy
                          ? null
                          : () async {
                              try {
                                await cubit.publish();
                              } on ExamDraftFailure {
                                return;
                              }
                              if (context.mounted) {
                                Navigator.of(context)
                                    .popUntil((route) => route.isFirst);
                              }
                            },
                    ),
                  ],
                  const SizedBox(height: UiSpacing.sp4),
                  if (file == null)
                    UiText.small(text.bookletMissing, color: colors.ink2),
                  UiText.small(text.previewNotice, color: colors.ink2),
                  const SizedBox(height: UiSpacing.sp3),
                  AppAction(
                    variant: AppActionVariant.secondary,
                    label: text.previewExam,
                    icon: UiIconKind.eye,
                    onPressed: busy
                        ? null
                        : () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => ExamParticipationPage(
                                examId: examId,
                                title: title,
                                questionCount: questionCount,
                                durationMinutes: durationMinutes,
                                isPreview: true,
                                bookletFileId: file,
                                writtenPreview:
                                    type == ExamCreationType.descriptive,
                              ),
                            ),
                          ),
                  ),
                  const SizedBox(height: 12),
                  AppAction(
                    variant: AppActionVariant.quiet,
                    label: text.previewResults,
                    icon: UiIconKind.activity,
                    onPressed: busy
                        ? null
                        : () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => ExamResultsPage(
                                examId: examId,
                                written: !objective,
                              ),
                            ),
                          ),
                  ),
                  const SizedBox(height: 12),
                  if (objective)
                    AppAction(
                      variant: AppActionVariant.quiet,
                      label: text.previewDescriptive,
                      icon: UiIconKind.image,
                      onPressed: busy
                          ? null
                          : () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => ExamParticipationPage(
                                  examId: examId,
                                  title: title,
                                  bookletFileId: file,
                                  questionCount: questionCount,
                                  durationMinutes: durationMinutes,
                                  isPreview: true,
                                  writtenPreview: true,
                                ),
                              ),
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
