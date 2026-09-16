import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ui_kit/ui_kit.dart';

import 'package:azmoon_saz/app/l10n/app_localizations.dart';
import 'package:azmoon_saz/app/widgets/app_back_button.dart';
import 'package:azmoon_saz/features/exam_participation/cubit/exam_access_cubit.dart';
import 'package:azmoon_saz/features/exam_participation/data/attempt_repository.dart';
import 'package:azmoon_saz/features/exam_participation/models/participant_exam.dart';
import 'package:azmoon_saz/features/exam_participation/view/exam_participation_page.dart';
import 'package:azmoon_saz/features/descriptive_participation/view/descriptive_participation_page.dart';

final class ExamCodePage extends StatelessWidget {
  const ExamCodePage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) => ExamAccessCubit(context.read<AttemptRepository>()),
    child: const _ExamCodeView(),
  );
}

final class _ExamCodeView extends StatelessWidget {
  const _ExamCodeView();

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    return BlocListener<ExamAccessCubit, ExamAccessState>(
      listenWhen: (previous, current) =>
          previous.status != current.status || previous.exam != current.exam,
      listener: (context, state) {
        switch (state.status) {
          case ExamAccessStatus.success when state.exam != null:
            _openAttempt(context, state.exam!);
          case ExamAccessStatus.error:
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(_messageFor(text, state.errorCode))),
            );
          case ExamAccessStatus.initial ||
              ExamAccessStatus.loading ||
              ExamAccessStatus.success:
            break;
        }
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          leading: const AppBackButton(),
          title: Text(text.enterExamCode),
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
          title: Text(text.startMainAttempt),
          content: Text(text.practiceChoiceDescription),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(text.startMainAttempt),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(text.startPracticeAttempt),
            ),
          ],
        ),
      );
      if (!context.mounted) return;
      if (choice == null) return;
      practice = choice;
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => exam.isDescriptive
            ? DescriptiveParticipationPage(examId: exam.id, title: exam.title)
            : ExamParticipationPage(
                examId: exam.id,
                title: exam.title,
                questionCount: exam.questionCount,
                durationMinutes:
                    (exam.durationSeconds / Duration.secondsPerMinute).ceil(),
                practice: practice,
              ),
      ),
    );
  }

  String _messageFor(AppLocalizations text, String? errorCode) =>
      switch (errorCode) {
        'exam_code_required' => text.examCodeRequired,
        'attempt_exam_unavailable' => text.examCodeUnavailable,
        _ => text.networkUnavailable,
      };
}

final class _ExamCodeForm extends StatefulWidget {
  const _ExamCodeForm();

  @override
  State<_ExamCodeForm> createState() => _ExamCodeFormState();
}

final class _ExamCodeFormState extends State<_ExamCodeForm> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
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
                    UiTextEntry(
                      controller: _controller,
                      textInputAction: TextInputAction.done,
                      label: text.examCode,
                      onSubmitted: context.read<ExamAccessCubit>().resolve,
                    ),
                    const SizedBox(height: 20),
                    BlocBuilder<ExamAccessCubit, ExamAccessState>(
                      builder: (context, state) => UiAction.primary(
                        label: text.startExam,
                        leadingIcon: UiIconKind.play,
                        isLoading: state.status == ExamAccessStatus.loading,
                        onPressed: state.status == ExamAccessStatus.loading
                            ? null
                            : () => context.read<ExamAccessCubit>().resolve(
                                _controller.text,
                              ),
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
