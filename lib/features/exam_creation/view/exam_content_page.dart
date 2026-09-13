import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/widgets/app_action.dart';
import '../../../app/widgets/app_back_button.dart';
import '../../../app/widgets/app_icon.dart';
import '../../../app/widgets/app_pressable.dart';
import '../../../app/widgets/app_surface.dart';
import '../../authentication/cubit/authentication_cubit.dart';
import '../cubit/exam_creation_cubit.dart';
import '../data/exam_repository.dart';
import '../data/local_answer_key_repository.dart';
import '../data/local_file_storage_repository.dart';
import '../models/exam_creation_type.dart';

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
              padding: EdgeInsets.all(constraints.maxWidth >= 600 ? 32 : 20),
              children: [
                Text(
                  text.contentSetupDescription,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 24),
                _BookletCard(
                  attached: _bookletAttached,
                  name: _bookletName,
                  uploading: _uploading,
                  onTap: _uploadBooklet,
                ),
                if (isObjective) ...[
                  const SizedBox(height: 28),
                  Text(
                    text.answerKey,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 6),
                  Text(text.answerKeyDescription),
                  const SizedBox(height: 16),
                  _AnswerKeyGrid(
                    questionCount: widget.questionCount,
                    answers: _answers,
                    onChanged: (question, option) =>
                        setState(() => _answers[question] = option),
                  ),
                ],
                const SizedBox(height: 28),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: AppAction(
                    label: text.saveContent,
                    icon: Icons.check_rounded,
                    onPressed: _saveContent,
                  ),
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
    final colors = Theme.of(context).colorScheme;
    return AppPressable(
      onTap: onTap,
      variant: AppPressableVariant.surface,
      semanticLabel: attached ? text.bookletAttached : text.uploadBooklet,
      child: AppSurface(
        padding: EdgeInsets.zero,
        child: ListTile(
          contentPadding: const EdgeInsetsDirectional.fromSTEB(20, 12, 16, 12),
          leading: CircleAvatar(
            backgroundColor: colors.primaryContainer,
            child: AppIcon(
              kind: attached ? AppIconKind.check : AppIconKind.upload,
              color: colors.onPrimaryContainer,
            ),
          ),
          title: Text(
            uploading
                ? text.uploading
                : attached
                ? text.bookletAttached
                : text.uploadBooklet,
          ),
          subtitle: Text(
            attached ? name ?? text.demoBookletName : text.bookletDescription,
          ),
          trailing: const AppIcon(kind: AppIconKind.left),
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
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: List.generate(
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
          SizedBox(width: 48, child: Text('$question')),
          Expanded(
            child: Wrap(
              spacing: 8,
              runSpacing: 4,
              children: List.generate(
                optionLabels.length,
                (option) => ChoiceChip(
                  label: Text(optionLabels[option]),
                  selected: selectedOption == option,
                  onSelected: (_) => onChanged(question, option),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
