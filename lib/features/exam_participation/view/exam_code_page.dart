import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/widgets/app_back_button.dart';
import '../../../app/widgets/app_action.dart';
import '../../../app/widgets/app_icon.dart';
import '../../../app/widgets/app_surface.dart';
import '../cubit/exam_access_cubit.dart';
import '../data/attempt_repository.dart';
import '../models/participant_exam.dart';
import 'exam_participation_page.dart';
import '../../descriptive_participation/view/descriptive_participation_page.dart';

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

  void _openAttempt(BuildContext context, ParticipantExam exam) {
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
            padding: EdgeInsets.all(constraints.maxWidth >= 600 ? 32 : 20),
            children: [
              AppSurface(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 28,
                      child: const AppIcon(
                        kind: AppIconKind.clipboard,
                        size: 28,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      text.enterExamCode,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text(text.examCodeDescription),
                    const SizedBox(height: 24),
                    TextField(
                      controller: _controller,
                      autofocus: true,
                      autocorrect: false,
                      enableSuggestions: false,
                      textInputAction: TextInputAction.done,
                      decoration: InputDecoration(
                        labelText: text.examCode,
                        border: const OutlineInputBorder(),
                      ),
                      onSubmitted: context.read<ExamAccessCubit>().resolve,
                    ),
                    const SizedBox(height: 20),
                    BlocBuilder<ExamAccessCubit, ExamAccessState>(
                      builder: (context, state) => Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: AppAction(
                          label: text.startExam,
                          icon: Icons.play_arrow_rounded,
                          isLoading: state.status == ExamAccessStatus.loading,
                          onPressed: state.status == ExamAccessStatus.loading
                              ? null
                              : () => context.read<ExamAccessCubit>().resolve(
                                  _controller.text,
                                ),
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
