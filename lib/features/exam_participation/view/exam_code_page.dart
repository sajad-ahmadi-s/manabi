import 'package:manabi/app/widgets/app_icon_button.dart';
import 'package:flutter/services.dart' show Clipboard;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ui_kit/ui_kit.dart';

import 'package:manabi/app/l10n/app_localizations.dart';
import 'package:manabi/app/widgets/app_back_button.dart';
import 'package:manabi/features/exam_participation/cubit/exam_access_cubit.dart';
import 'package:manabi/features/exam_participation/data/attempt_repository.dart';
import 'package:manabi/features/exam_participation/models/participant_exam.dart';
import 'package:manabi/features/exam_participation/view/exam_participation_page.dart';
import 'package:manabi/features/descriptive_participation/view/descriptive_participation_page.dart';

final class ExamCodePage extends StatelessWidget {
  const ExamCodePage({super.key, this.onFinished});
  final VoidCallback? onFinished;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) => ExamAccessCubit(context.read<AttemptRepository>()),
    child: _ExamCodeView(onFinished),
  );
}

final class _ExamCodeView extends StatelessWidget {
  const _ExamCodeView(this.onFinished);
  final VoidCallback? onFinished;

  @override
  Widget build(BuildContext context) {
    return BlocListener<ExamAccessCubit, ExamAccessState>(
      listenWhen: (previous, current) =>
          previous.status != current.status || previous.exam != current.exam,
      listener: (context, state) {
        if (state.status == ExamAccessStatus.success && state.exam != null) {
          _openAttempt(context, state.exam!);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          leading: const AppBackButton(),
        ),
        body: const _ExamCodeForm(),
      ),
    );
  }

  Future<void> _openAttempt(BuildContext context, ParticipantExam exam) async {
    var practice = false;
    if (exam.practiceEnabled && !exam.isDescriptive) {
      final text = AppLocalizations.of(context)!;
      final choice = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          scrollable: true,
          title: Text(text.attemptChoice),
          content: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              UiText.h3(exam.title),
              const SizedBox(height: 12),
              Text(text.practiceChoiceDescription),
              if (exam.practiceAttemptLimit > 0)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    '${text.practiceLimitLabel} · ${exam.practiceAttemptLimit}',
                  ),
                ),
              const SizedBox(height: 12),
              Text(text.attemptResumeHint),
            ],
          ),
          actions: [
            UiAction.quiet(
              onPressed: () => Navigator.of(context).pop(),
              label: text.cancel,
            ),
            UiAction.quiet(
              onPressed: () => Navigator.of(context).pop(false),
              label: text.startMainAttempt,
            ),
            UiAction.primary(
              onPressed: () => Navigator.of(context).pop(true),
              label: text.startPracticeAttempt,
            ),
          ],
        ),
      );
      if (!context.mounted) return;
      if (choice == null) return;
      practice = choice;
    }
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => exam.isDescriptive
            ? DescriptiveParticipationPage(
                examId: exam.id,
                examOwnerId: exam.examOwnerId,
                bookletFileId: exam.bookletFileId,
                title: exam.title,
              )
            : ExamParticipationPage(
                examId: exam.id,
                examOwnerId: exam.examOwnerId,
                bookletFileId: exam.bookletFileId,
                title: exam.title,
                questionCount: exam.questionCount,
                durationMinutes:
                    (exam.durationSeconds / Duration.secondsPerMinute).ceil(),
                practice: practice,
              ),
      ),
    );
    onFinished?.call();
  }
}

final class _ExamCodeForm extends StatefulWidget {
  const _ExamCodeForm();

  @override
  State<_ExamCodeForm> createState() => _ExamCodeFormState();
}

final class _ExamCodeFormState extends State<_ExamCodeForm> {
  String _messageFor(AppLocalizations text, String? errorCode) =>
      switch (errorCode) {
        'exam_code_required' => text.examCodeRequired,
        'attempt_exam_unavailable' => text.examCodeUnavailable,
        _ => text.networkUnavailable,
      };
  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (!mounted ||
        data?.text == null ||
        context.read<ExamAccessCubit>().state.status ==
            ExamAccessStatus.loading) {
      return;
    }
    final value = data!.text!;
    _controller.value = TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
    );
  }

  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final state = context.watch<ExamAccessCubit>().state;
    final busy = state.status == ExamAccessStatus.loading;
    return LayoutBuilder(
      builder: (context, constraints) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              constraints.maxWidth >= 600 ? 32 : 20,
              constraints.maxWidth >= 600 ? 32 : 20,
              constraints.maxWidth >= 600 ? 32 : 20,
              (constraints.maxWidth >= 600 ? 32 : 20) +
                  MediaQuery.viewPaddingOf(context).bottom,
            ),
            children: [
              UiSurface(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const UiIcon(kind: UiIconKind.clipboard, size: 32),
                    const SizedBox(height: 20),
                    UiText.h1(text.enterExamCode),
                    const SizedBox(height: 8),
                    UiText.body(text.examCodeDescription),
                    const SizedBox(height: 24),
                    UiText.body(text.examCode),
                    const SizedBox(height: 8),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Semantics(
                        label: text.examCode,
                        child: UiTextEntry(
                          controller: _controller,
                          enabled: !busy,
                          autocorrect: false,
                          enableSuggestions: false,
                          textInputAction: TextInputAction.done,
                          suffix: AppIconButton(
                            tooltip: MaterialLocalizations.of(context)
                                .pasteButtonLabel,
                            onPressed: busy ? null : _paste,
                            icon: UiIconKind.clipboard,
                          ),
                          onSubmitted: context.read<ExamAccessCubit>().resolve,
                        ),
                      ),
                    ),
                    if (state.status == ExamAccessStatus.error)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Semantics(
                          liveRegion: true,
                          child: Text(
                            _messageFor(text, state.errorCode),
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        ),
                      ),
                    const SizedBox(height: 20),
                    UiAction.primary(
                      label: text.startExam,
                      leadingIcon: UiIconKind.play,
                      isLoading: state.status == ExamAccessStatus.loading,
                      onPressed: state.status == ExamAccessStatus.loading
                          ? null
                          : () => context.read<ExamAccessCubit>().resolve(
                              _controller.text,
                            ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
