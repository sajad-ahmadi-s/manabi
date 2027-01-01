import 'package:manabi/app/widgets/app_icon_button.dart';
import 'package:manabi/app/widgets/app_action.dart';
import 'package:manabi/features/demo/cubit/demo_cubit.dart';
import 'package:manabi/features/demo/data/demo_repository.dart';
import 'package:manabi/features/demo/logic/classroom.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:manabi/app/l10n/app_localizations.dart';
import 'package:manabi/app/widgets/app_back_button.dart';
import 'package:manabi/features/authentication/cubit/authentication_cubit.dart';
import 'package:manabi/features/authentication/models/account_role.dart';
import 'package:manabi/features/authentication/view/access_denied_page.dart';
import 'package:manabi/features/descriptive_participation/data/local_descriptive_repository.dart';
import 'package:manabi/features/descriptive_participation/cubit/written_cubit.dart';
import 'package:manabi/features/descriptive_participation/logic/written_rules.dart';
import 'package:manabi/features/exam_participation/widgets/in_app_exam_pdf_viewer.dart';
import 'package:manabi/features/exam_participation/logic/attempt_rules.dart';

final class DescriptiveParticipationPage extends StatelessWidget {
  const DescriptiveParticipationPage({
    required this.examId,
    this.attemptId,
    this.bookletFileId,
    this.examOwnerId,
    this.title,
    super.key,
  });
  final String examId;
  final String? attemptId;
  final String? bookletFileId;
  final String? examOwnerId;
  final String? title;
  @override
  Widget build(BuildContext context) {
    final session = context.select((AuthenticationCubit c) => c.state.session);
    if (session == null || session.role != AccountRole.student) {
      return const AccessDeniedPage();
    }
    return BlocProvider(
      key: ValueKey((session.userId, examId, attemptId)),
      create: (context) => WrittenCubit(
        context.read<DescriptiveRepository>(),
        pickAnswerPage,
        sample:
            context.read<DemoCubit?>()?.state.active == true &&
                examId == tilesCode
            ? sampleDrawing
            : null,
        ownerId: session.userId,
        examId: examId,
        attemptId: attemptId,
        bookletFileId: bookletFileId,
        examOwnerId: examOwnerId,
      )..load(),
      child: WrittenExamView(title: title),
    );
  }
}

final class WrittenExamView extends StatelessWidget {
  const WrittenExamView({this.title, super.key});
  final String? title;
  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final state = context.watch<WrittenCubit>().state;
    final cubit = context.read<WrittenCubit>();
    final attempt = state.attempt;
    return Scaffold(
      backgroundColor: UiTheme.of(context).colors.cream0,
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(
          title ?? text.descriptiveExam,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          if (state.localDeadline case final deadline?
              when !attempt!.submitted && !attempt.expired)
            _RemainingTime(deadline: deadline),
        ],
      ),
      body: InAppExamPdfViewer(
        visible: state.open,

        title: text.questionBooklet,
        bytes: state.booklet,
        issue: state.bookletIssue,
        loading: state.loadingBooklet,
        onRetry: cubit.retryBooklet,
        onClose: cubit.closeBooklet,
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 860),
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  UiText.h2(text.descriptiveTitle),
                  const SizedBox(height: 8),
                  UiText.body(text.descriptiveDescription),
                  if (state.status == WrittenStatus.loading)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: LinearProgressIndicator(),
                    ),
                  if (state.issue case final issue?) ...[
                    Text(switch (issue) {
                      WrittenIssue.limit => text.pageLimit,
                      WrittenIssue.invalidImage => text.invalidImage,
                      WrittenIssue.tooLarge => text.imageTooLarge,
                      WrittenIssue.unavailable => text.writtenFailure,
                    }),
                    AppAction(
                      variant: AppActionVariant.secondary,
                      label: text.retry,
                      onPressed: cubit.load,
                    ),
                  ],
                  if (attempt != null) ...[
                    if (attempt.submitted)
                      UiText.h3(text.descriptiveSubmitted)
                    else if (attempt.expired)
                      UiText.h3(text.attemptDeadlinePassed)
                    else if (!state.open)
                      AppAction(
                        variant: AppActionVariant.secondary,
                        label: text.openBooklet,
                        icon: UiIconKind.eye,
                        onPressed: cubit.openBooklet,
                      ),
                    const SizedBox(height: 18),
                    const _AnswerPages(),
                    const SizedBox(height: 18),
                    if (!attempt.submitted && !attempt.expired)
                      AppAction(
                        label: text.submitDescriptiveAnswers,
                        icon: UiIconKind.check,
                        onPressed: state.writable && attempt.pages.isNotEmpty
                            ? () => _confirm(context)
                            : null,
                      ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _confirm(BuildContext context) async {
    final text = AppLocalizations.of(context)!;
    final accepted = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(text.submitAttemptDescription),
        actions: [
          AppAction(
            variant: AppActionVariant.quiet,
            onPressed: () => Navigator.pop(context, false),
            label: text.cancel,
          ),
          AppAction(
            onPressed: () => Navigator.pop(context, true),
            label: text.confirm,
          ),
        ],
      ),
    );
    if (accepted == true && context.mounted) {
      await context.read<WrittenCubit>().submit();
    }
  }
}

final class _AnswerPages extends StatelessWidget {
  const _AnswerPages();
  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final cubit = context.read<WrittenCubit>();
    final state = context.watch<WrittenCubit>().state;
    final attempt = state.attempt!;
    return UiSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          UiText.h3(
            '${text.answerPages} · \u2066${attempt.pages.length} / 20\u2069',
          ),
          const SizedBox(height: 8),
          UiText.body(text.pageOrder),
          const SizedBox(height: UiSpacing.sp2),
          LinearProgressIndicator(
            value: (attempt.pages.length / 20).clamp(0.0, 1.0),
          ),
          const SizedBox(height: UiSpacing.sp3),
          if (attempt.pages.isEmpty) UiText.body(text.noAnswerPages),
          for (final (index, page) in attempt.pages.indexed)
            Material(
              key: ValueKey(page.id),
              type: MaterialType.transparency,
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const UiIcon(kind: UiIconKind.eye, size: 20),
                onTap: () async {
                  cubit.previewPage(page.id);
                  await showDialog<void>(
                    context: context,
                    builder: (_) => BlocProvider.value(
                      value: cubit,
                      child: _PagePreview(page: page),
                    ),
                  );
                  cubit.closePreview();
                },
                title: Text('${text.answerPage} ${index + 1}'),
                subtitle: Text(
                  page.name,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: state.writable
                    ? AppIconButton(
                        tooltip: text.removeAnswerPage,
                        icon: UiIconKind.trash,
                        onPressed: () => cubit.remove(page.id),
                      )
                    : null,
              ),
            ),
          if (cubit.sample != null && !attempt.submitted && !attempt.expired)
            AppAction(
              variant: AppActionVariant.quiet,
              onPressed: state.writable ? cubit.addSample : null,
              label: text.demoDrawing,
            ),
          if (!attempt.submitted && !attempt.expired)
            AppAction(
              variant: AppActionVariant.secondary,
              label: text.addAnswerPage,
              icon: UiIconKind.plus,
              onPressed: state.writable ? cubit.add : null,
            ),
        ],
      ),
    );
  }
}

final class _PagePreview extends StatelessWidget {
  const _PagePreview({required this.page});
  final LocalAnswerImage page;
  @override
  Widget build(BuildContext context) {
    final state = context.watch<WrittenCubit>().state;
    final text = AppLocalizations.of(context)!;
    final bytes = state.previewBytes;
    return Dialog.fullscreen(
      child: SafeArea(
        child: Column(
          children: [
            ListTile(
              title: Text(
                page.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: AppIconButton(
                icon: UiIconKind.x,
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ),
            Expanded(
              child: Center(
                child: state.previewFailed
                    ? Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(text.imageUnavailable),
                          AppAction(
                            variant: AppActionVariant.quiet,
                            onPressed: () => context
                                .read<WrittenCubit>()
                                .previewPage(page.id),
                            label: text.retry,
                          ),
                        ],
                      )
                    : bytes == null
                    ? const CircularProgressIndicator()
                    : InteractiveViewer(
                        maxScale: 6,
                        child: Image.memory(
                          bytes,
                          fit: BoxFit.contain,
                          errorBuilder: (_, _, _) =>
                              Text(text.imageUnavailable),
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final class _RemainingTime extends StatelessWidget {
  const _RemainingTime({required this.deadline});
  final DateTime deadline;
  @override
  Widget build(BuildContext context) {
    final cubit = context.read<WrittenCubit>();
    return StreamBuilder<Duration>(
      stream: cubit.countdown(deadline),
      initialData: timeLeft(deadline, DateTime.now()),
      builder: (context, snapshot) => Padding(
        padding: const EdgeInsetsDirectional.only(end: 16),
        child: AttemptTimer(remaining: snapshot.data!),
      ),
    );
  }
}
