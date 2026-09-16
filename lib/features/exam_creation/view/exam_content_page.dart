import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ui_kit/ui_kit.dart';

import 'package:azmoon_saz/app/l10n/app_localizations.dart';
import 'package:azmoon_saz/app/widgets/app_back_button.dart';
import 'package:azmoon_saz/features/authentication/cubit/authentication_cubit.dart';
import 'package:azmoon_saz/features/exam_creation/cubit/exam_creation_cubit.dart';
import 'package:azmoon_saz/features/exam_creation/data/exam_repository.dart';
import 'package:azmoon_saz/features/exam_creation/data/local_answer_key_repository.dart';
import 'package:azmoon_saz/features/exam_creation/data/local_file_storage_repository.dart';
import 'package:azmoon_saz/features/exam_creation/models/exam_creation_type.dart';

final class ExamContentPage extends StatefulWidget {
  const ExamContentPage({
    super.key,
    required this.examId,
    required this.questionCount,
  });

  final String examId;
  final int questionCount;

  @override
  State<ExamContentPage> createState() => _ExamContentPageState();
}

final class _ExamContentPageState extends State<ExamContentPage> {
  bool _bookletAttached = false;
  String? _bookletName;
  bool _uploading = false;
  final Map<int, int> _answers = {};

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final isObjective = context.select<ExamCreationCubit, bool>(
      (cubit) => cubit.state.type == ExamCreationType.multipleChoice,
    );
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: const AppBackButton(),
        title: Text(text.contentSetup),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) => Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 860),
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                constraints.maxWidth >= 600 ? 32 : 20,
                constraints.maxWidth >= 600 ? 32 : 20,
                constraints.maxWidth >= 600 ? 32 : 20,
                (constraints.maxWidth >= 600 ? 32 : 20) +
                    MediaQuery.viewPaddingOf(context).bottom,
              ),
              children: [
                UiText.body(text.contentSetupDescription),
                const SizedBox(height: 24),
                _BookletCard(
                  attached: _bookletAttached,
                  name: _bookletName,
                  uploading: _uploading,
                  onTap: _uploadBooklet,
                ),
                if (isObjective) ...[
                  const SizedBox(height: 28),
                  UiText.h2(text.answerKey),
                  const SizedBox(height: 6),
                  UiText.body(text.answerKeyDescription),
                  const SizedBox(height: 16),
                  _AnswerKeyGrid(
                    questionCount: widget.questionCount,
                    answers: _answers,
                    onChanged: (question, option) =>
                        setState(() => _answers[question] = option),
                  ),
                ],
                const SizedBox(height: 28),
                UiAction.primary(
                  label: text.saveContent,
                  leadingIcon: UiIconKind.check,
                  onPressed: _saveContent,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _uploadBooklet() async {
    final session = context.read<AuthenticationCubit>().state.session;
    if (session == null) return;
    setState(() => _uploading = true);
    try {
      final file = await context.read<FileStorageRepository>().pickAndUploadPdf(
        ownerId: session.userId,
        examId: widget.examId,
      );
      if (!mounted) return;
      if (file != null) {
        context.read<ExamCreationCubit>().setBookletFileId(file.id);
      }
      setState(() {
        _bookletAttached = file != null;
        _bookletName = file?.name;
        _uploading = false;
      });
    } on FileStorageFailure catch (error) {
      if (!mounted) return;
      setState(() => _uploading = false);
      final text = AppLocalizations.of(context)!;
      final message = switch (error.code) {
        'file_too_large' => text.fileTooLarge,
        'storage_quota_exceeded' => text.storageQuotaExceeded,
        'file_transfer_failed' => text.networkUnavailable,
        _ => text.invalidPdf,
      };
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<void> _saveContent() async {
    final session = context.read<AuthenticationCubit>().state.session;
    if (session == null) return;
    try {
      final cubit = context.read<ExamCreationCubit>();
      await cubit.saveDraft();
      if (!mounted) return;
      if (cubit.state.type == ExamCreationType.multipleChoice) {
        await context.read<AnswerKeyRepository>().save(
          ownerId: session.userId,
          examId: cubit.state.id,
          answers: _answers,
        );
      }
      if (mounted) Navigator.of(context).pop();
    } on ExamDraftFailure catch (error) {
      if (mounted) _showContentError(error.code);
    } on AnswerKeyFailure catch (error) {
      if (mounted) _showContentError(error.code);
    }
  }

  void _showContentError(String code) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          code.endsWith('remote_failure')
              ? AppLocalizations.of(context)!.networkUnavailable
              : AppLocalizations.of(context)!.invalidExamDraft,
        ),
      ),
    );
  }
}

final class _BookletCard extends StatelessWidget {
  const _BookletCard({
    required this.attached,
    required this.name,
    required this.uploading,
    required this.onTap,
  });

  final bool attached;
  final String? name;
  final bool uploading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    return UiPressable(
      onTap: onTap,
      variant: UiPressableVariant.surface,
      semanticLabel: attached ? text.bookletAttached : text.uploadBooklet,
      child: UiSurface(
        variant: UiSurfaceVariant.row,
        child: ListTile(
          contentPadding: const EdgeInsetsDirectional.fromSTEB(20, 12, 16, 12),
          leading: UiIcon(
            kind: attached ? UiIconKind.check : UiIconKind.upload,
            size: 22,
          ),
          title: UiText.h3(
            uploading
                ? text.uploading
                : attached
                ? text.bookletAttached
                : text.uploadBooklet,
          ),
          subtitle: UiText.body(
            attached ? name ?? text.demoBookletName : text.bookletDescription,
          ),
          trailing: const UiIcon(kind: UiIconKind.left),
        ),
      ),
    );
  }
}

final class _AnswerKeyGrid extends StatelessWidget {
  const _AnswerKeyGrid({
    required this.questionCount,
    required this.answers,
    required this.onChanged,
  });

  final int questionCount;
  final Map<int, int> answers;
  final void Function(int question, int option) onChanged;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    return UiSurface(
      child: Column(
        children: [
          ...List.generate(
            questionCount,
            (index) => _AnswerRow(
              question: index + 1,
              selectedOption: answers[index + 1],
              onChanged: onChanged,
              optionLabels: [
                text.optionA,
                text.optionB,
                text.optionC,
                text.optionD,
              ],
            ),
          ),
        ],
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
