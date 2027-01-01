import 'package:manabi/app/widgets/app_page_choice.dart';
import 'package:manabi/app/widgets/app_toast.dart';

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ui_kit/ui_kit.dart';

import 'package:manabi/app/l10n/app_localizations.dart';
import 'package:manabi/app/widgets/app_back_button.dart';
import 'package:manabi/app/widgets/app_action.dart';
import 'package:manabi/app/widgets/app_modal.dart';
import 'package:manabi/features/authentication/cubit/authentication_cubit.dart';
import 'package:manabi/features/exam_creation/data/local_file_storage_repository.dart';
import 'package:manabi/features/authentication/view/access_denied_page.dart';
import 'package:manabi/features/authentication/models/account_role.dart';
import 'package:manabi/features/exam_participation/data/attempt_repository.dart';
import 'package:manabi/features/exam_participation/cubit/participation_cubit.dart';
import 'package:manabi/features/exam_participation/logic/attempt_rules.dart';
import 'package:manabi/features/exam_participation/models/attempt_record.dart';
import 'package:manabi/features/exam_participation/widgets/in_app_exam_pdf_viewer.dart';
import 'package:manabi/features/results/data/local_results_repository.dart';
import 'package:manabi/features/results/view/exam_results_page.dart';

final class ExamParticipationPage extends StatelessWidget {
  const ExamParticipationPage({
    super.key,
    this.examId = 'algebra-final',
    this.examOwnerId,
    this.attemptId,
    this.title,
    this.bookletFileId,
    this.questionCount = 10,
    this.durationMinutes = 45,
    this.isPreview = false,
    this.writtenPreview = false,
    this.practice = false,
  });

  final String examId;
  final String? examOwnerId;
  final String? attemptId;
  final String? title;
  final String? bookletFileId;
  final int questionCount;
  final int durationMinutes;
  final bool isPreview;
  final bool writtenPreview;
  final bool practice;

  @override
  Widget build(BuildContext context) {
    final session = context.select(
      (AuthenticationCubit auth) => auth.state.session,
    );
    if (session == null ||
        (session.role == AccountRole.organizer) != isPreview ||
        (isPreview && examOwnerId != null && examOwnerId != session.userId)) {
      return const AccessDeniedPage();
    }
    return BlocProvider(
      key: ValueKey((
        session.userId,
        examId,
        attemptId,
        practice,
        isPreview,
        writtenPreview,
        bookletFileId,
      )),
      create: (context) => ParticipationCubit(
        repository: context.read<AttemptRepository>(),
        results: context.read<ObjectiveResultRepository?>(),
        files: context.read<FileStorageRepository?>(),
        ownerId: session.userId,
        examId: examId,
        attemptId: attemptId,
        examOwnerId: examOwnerId,
        questionCount: questionCount,
        duration: Duration(minutes: durationMinutes),
        practice: practice,
        preview: isPreview,
        writtenPreview: writtenPreview,
        bookletFileId: bookletFileId,
      )..start(),
      child: _ParticipationView(title: title),
    );
  }
}

final class _ParticipationView extends StatefulWidget {
  const _ParticipationView({this.title});
  final String? title;
  @override
  State<_ParticipationView> createState() => _ParticipationViewState();
}

final class _ParticipationViewState extends State<_ParticipationView> {
  late final Timer _timer;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    final cubit = context.read<ParticipationCubit>();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => cubit.tick());
    _lifecycle = AppLifecycleListener(onResume: cubit.resume);
  }

  @override
  void dispose() {
    _timer.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<ParticipationCubit, ParticipationState>(
        listenWhen: (before, after) =>
            after.event != null && before.event != after.event,
        listener: (context, state) {
          final cubit = context.read<ParticipationCubit>();
          final event = state.event!;
          cubit.consumeEvent();
          final text = AppLocalizations.of(context)!;
          if (event == ParticipationEvent.previewFinished ||
              event == ParticipationEvent.practiceFinished) {
            if (event == ParticipationEvent.practiceFinished) {
              showAppToast(context, text.practiceFinished);
            }
            Navigator.of(context).pop();
            return;
          }
          if (event == ParticipationEvent.results) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute<void>(
                builder: (_) => ExamResultsPage(
                  examId: cubit.examId,
                  attemptId: cubit.serverBacked ? state.record!.id : null,
                  examTitle: widget.title,
                ),
              ),
            );
            return;
          }
          final message = switch (event) {
            ParticipationEvent.stale => text.attemptChanged,
            ParticipationEvent.closed => text.attemptDeadlinePassed,
            ParticipationEvent.unavailable => text.examCodeUnavailable,
            ParticipationEvent.rejected => text.attemptRejected,
            ParticipationEvent.restored => text.attemptRestored,
            _ => text.networkUnavailable,
          };
          showAppToast(
            context,
            message,
            tone: event == ParticipationEvent.restored
                ? UiFeedbackTone.info
                : UiFeedbackTone.warning,
          );
        },
        builder: (context, state) {
          final cubit = context.read<ParticipationCubit>();
          final text = AppLocalizations.of(context)!;
          if (state.issue case final AttemptIssue failure) {
            final theme = UiTheme.of(context);
            return Scaffold(
              backgroundColor: theme.colors.cream0,
              appBar: AppBar(
                automaticallyImplyLeading: false,
                leading: const AppBackButton(),
                backgroundColor: theme.colors.cream0,
                surfaceTintColor: const Color(0x00000000),
                title: _ExamAppBarTitle(widget.title ?? text.demoExamName),
              ),
              body: _AttemptLoadError(
                message: switch (failure) {
                  AttemptIssue.quota =>
                    cubit.practice
                        ? text.practiceLimitReached
                        : text.participantQuotaReached,
                  AttemptIssue.result => text.attemptResultRetry,
                  AttemptIssue.restore ||
                  AttemptIssue.verifySubmission => text.attemptRestoreRetry,
                  AttemptIssue.unavailable => text.examCodeUnavailable,
                  AttemptIssue.closed => text.attemptDeadlinePassed,
                  AttemptIssue.rejected => text.attemptRejected,
                  _ => text.networkUnavailable,
                },
                onRetry: cubit.retry,
              ),
            );
          }
          if (state.record == null) {
            return Scaffold(
              backgroundColor: UiTheme.of(context).colors.cream0,
              body: const Center(child: UiProgressRing(value: 0, size: 48)),
            );
          }
          final theme = UiTheme.of(context);
          return Scaffold(
            backgroundColor: theme.colors.cream0,
            appBar: AppBar(
              automaticallyImplyLeading: false,
              leading: const AppBackButton(),
              backgroundColor: theme.colors.cream0,
              surfaceTintColor: const Color(0x00000000),
              title: _ExamAppBarTitle(widget.title ?? text.demoExamName),
              actions: [
                if (state.busy)
                  const Padding(
                    padding: EdgeInsetsDirectional.only(end: 12),
                    child: SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                AttemptTimer(remaining: state.remaining),
                const SizedBox(width: 16),
              ],
            ),
            body: _AttemptBody(state: state),
          );
        },
      );
}

final class _AttemptBody extends StatelessWidget {
  const _AttemptBody({required this.state});
  final ParticipationState state;
  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ParticipationCubit>();
    final text = AppLocalizations.of(context)!;
    return LayoutBuilder(
      builder: (context, constraints) {
        final padding = constraints.maxWidth >= 840 ? 24.0 : 16.0;
        final answers = cubit.preview ? state.answers : state.record!.answers;
        return InAppExamPdfViewer(
          visible: state.bookletVisible,
          bytes: state.booklet,
          title: text.questionBooklet,
          loading: state.bookletLoading,
          issue: state.bookletIssue,
          onRetry: cubit.retryBooklet,
          onClose: cubit.closeBooklet,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 860),
              child: SafeArea(
                top: false,
                bottom: false,
                child: Column(
                  children: [
                    Expanded(
                      child: ListView(
                        padding: EdgeInsets.all(padding),
                        children: [
                          if (cubit.preview)
                            UiText.body(text.previewNotice)
                          else
                            Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: UiPill(
                                label: cubit.practice
                                    ? text.practiceMode
                                    : text.mainExamMode,
                                tone: UiPillTone.info,
                              ),
                            ),
                          const SizedBox(height: 12),
                          if (!state.bookletVisible)
                            _BookletPreview(onOpen: cubit.openBooklet),
                          const SizedBox(height: 12),
                          if (cubit.writtenPreview)
                            UiSurface(
                              child: UiText.body(
                                text.writtenPreviewInstructions,
                              ),
                            )
                          else ...[
                            _AttemptContent(
                              question: state.question,
                              questionCount: cubit.questionCount,
                              selectedAnswer: state.answers[state.question],
                              onAnswerSelected: state.canWrite
                                  ? cubit.answer
                                  : null,
                            ),
                            const SizedBox(height: 12),
                            _QuestionNavigation(
                              questionCount: cubit.questionCount,
                              question: state.question,
                              answeredQuestions: answers.keys,
                              onQuestionSelected: cubit.selectQuestion,
                            ),
                          ],
                        ],
                      ),
                    ),
                    _SubmitPanel(state: state, answered: answers.length),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

final class _SubmitPanel extends StatelessWidget {
  const _SubmitPanel({required this.state, required this.answered});
  final ParticipationState state;
  final int answered;
  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ParticipationCubit>();
    final text = AppLocalizations.of(context)!;
    final theme = UiTheme.of(context);
    final submitted = state.record!.status == AttemptStatus.submitted;
    final ended =
        !cubit.preview &&
        !state.busy &&
        !state.refreshPending &&
        !submitted &&
        state.remaining == Duration.zero;
    return DecoratedBox(
      key: const ValueKey('attempt-submit-panel'),
      decoration: BoxDecoration(
        color: theme.colors.cream1,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(theme.radius.xl),
        ),
        border: Border(top: BorderSide(color: theme.colors.cream2)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (submitted)
                UiText.body(
                  cubit.practice
                      ? text.practiceFinished
                      : text.studentAttemptSubmitted,
                )
              else if (ended) ...[
                Semantics(liveRegion: true, child: UiText.h3(text.examEnded)),
                const SizedBox(height: 4),
              ],
              if (!cubit.writtenPreview) ...[
                Wrap(
                  spacing: 12,
                  runSpacing: 4,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    UiText.small(
                      '${text.answeredCount} · \u2066$answered / ${cubit.questionCount}\u2069',
                    ),
                    if (state.saving)
                      UiText.small(text.savingChoice)
                    else if (state.pendingQuestion case final q?)
                      UiAction.quiet(
                        onPressed: () => cubit.selectQuestion(q),
                        label: '${text.unconfirmedChoice} $q',
                      )
                    else if (!cubit.preview && answered > 0)
                      UiText.small(text.savedChoices),
                  ],
                ),
                const SizedBox(height: 8),
              ],
              if (ended)
                AppAction(
                  label: text.backToDashboard,
                  icon: UiIconKind.home,
                  onPressed: () =>
                      Navigator.of(context).popUntil((route) => route.isFirst),
                )
              else
                UiAction.primary(
                  label: cubit.preview
                      ? text.finishPreview
                      : text.submitAttempt,
                  leadingIcon: UiIconKind.check,
                  isLoading: state.submitting,
                  onPressed: cubit.preview
                      ? () => cubit.submit()
                      : !state.canWrite
                      ? null
                      : () => _confirmSubmit(context),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmSubmit(BuildContext context) async {
    final text = AppLocalizations.of(context)!;
    final cubit = context.read<ParticipationCubit>();
    final answered = cubit.state.answers.length;
    final total = cubit.questionCount;
    final confirmed = await showAppDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(text.submitAttempt),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(text.submitAttemptDescription),
            const SizedBox(height: 12),
            Text('${text.answeredCount} · \u2066$answered / $total\u2069'),
            Text('${text.unanswered} · \u2066${total - answered}\u2069'),
          ],
        ),
        actions: [
          UiAction.quiet(
            onPressed: () => Navigator.pop(context, false),
            label: text.cancel,
          ),
          UiAction.primary(
            onPressed: () => Navigator.pop(context, true),
            label: text.confirm,
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await context.read<ParticipationCubit>().submit(
      confirmedRevision: state.record!.revision,
    );
  }
}

final class _ExamAppBarTitle extends StatelessWidget {
  const _ExamAppBarTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = UiTheme.of(context);
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return Text(
      title,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        color: theme.colors.ink0,
        fontFamily: isRtl
            ? UiTypography.rtlFontFamily
            : UiTypography.interTightFontFamily,
        package: UiTypography.fontPackage,
        fontSize: 19,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

final class _AttemptLoadError extends StatelessWidget {
  const _AttemptLoadError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          AppAction(
            label: AppLocalizations.of(context)!.retry,
            onPressed: onRetry,
          ),
        ],
      ),
    ),
  );
}

final class _BookletPreview extends StatelessWidget {
  const _BookletPreview({required this.onOpen});

  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    return UiSurface(
      padding: const EdgeInsets.all(14),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        runSpacing: 8,
        spacing: 12,
        children: [
          UiText.h3(text.questionBooklet),
          UiAction.secondary(
            label: text.openBooklet,
            leadingIcon: UiIconKind.eye,
            onPressed: onOpen,
          ),
        ],
      ),
    );
  }
}

final class _AttemptContent extends StatelessWidget {
  const _AttemptContent({
    required this.questionCount,
    required this.question,
    required this.selectedAnswer,
    required this.onAnswerSelected,
  });

  final int questionCount;
  final int question;
  final int? selectedAnswer;
  final ValueChanged<int>? onAnswerSelected;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    return UiSurface(
      padding: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${text.question} \u2066$question / $questionCount\u2069',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 16),
            if (questionCount > 0) ...[
              const SizedBox(height: UiSpacing.sp2),
              LinearProgressIndicator(value: question / questionCount),
            ],
            const SizedBox(height: UiSpacing.sp4),
            UiText.h3(text.questionPrompt),
            const SizedBox(height: 24),
            Column(
              children: List.generate(
                4,
                (option) => _AnswerChoice(
                  label: _optionLabel(text, option),
                  selected: selectedAnswer == option,
                  onTap: onAnswerSelected == null
                      ? null
                      : () => onAnswerSelected!(option),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _optionLabel(AppLocalizations text, int option) {
    return switch (option) {
      0 => text.demoOptionA,
      1 => text.demoOptionB,
      2 => text.demoOptionC,
      _ => text.demoOptionD,
    };
  }
}

final class _AnswerChoice extends StatelessWidget {
  const _AnswerChoice({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: UiPressable(
        enabled: onTap != null,
        onTap: onTap,
        child: AnimatedContainer(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : UiTheme.of(context).motion.fast,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected
                  ? UiTheme.of(context).colors.primary
                  : Colors.transparent,
            ),
            color: selected
                ? UiTheme.of(context).colors.primary.withValues(alpha: .12)
                : null,
          ),
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
          child: Row(
            children: [
              ExcludeSemantics(child: UiRadio(selected: selected)),
              const SizedBox(width: 12),
              Expanded(child: Text(label)),
            ],
          ),
        ),
      ),
    );
  }
}

final class _QuestionNavigation extends StatelessWidget {
  const _QuestionNavigation({
    required this.questionCount,
    required this.question,
    required this.answeredQuestions,
    required this.onQuestionSelected,
  });

  final int question;
  final int questionCount;
  final Iterable<int> answeredQuestions;
  final ValueChanged<int> onQuestionSelected;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final answered = answeredQuestions.toSet();
    return UiSurface(
      padding: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              text.questionNavigation,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(
                questionCount,
                (index) => AppPageChoice(
                  label: '${index + 1}',
                  selected: question == index + 1,
                  answered: answered.contains(index + 1),
                  onPressed: () => onQuestionSelected(index + 1),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
