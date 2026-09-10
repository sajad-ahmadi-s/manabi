import 'package:flutter/material.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/widgets/app_action.dart';
import '../../../app/widgets/app_icon.dart';

final class ExamParticipationPage extends StatefulWidget {
  const ExamParticipationPage({super.key});

  @override
  State<ExamParticipationPage> createState() => _ExamParticipationPageState();
}

final class _ExamParticipationPageState extends State<ExamParticipationPage> {
  int _question = 1;
  final Map<int, int> _answers = {};

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(text.demoExamName),
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const AppIcon(kind: AppIconKind.right),
        ),
        actions: [
          _TimerBadge(label: text.demoTimer),
          const SizedBox(width: 16),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 840;
          final content = _AttemptContent(
            question: _question,
            selectedAnswer: _answers[_question],
            onAnswerSelected: (answer) =>
                setState(() => _answers[_question] = answer),
          );
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1180),
              child: ListView(
                padding: EdgeInsets.all(wide ? 32 : 20),
                children: [
                  if (wide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: content),
                        const SizedBox(width: 20),
                        const SizedBox(width: 300, child: _BookletPreview()),
                      ],
                    )
                  else ...[
                    const _BookletPreview(),
                    const SizedBox(height: 16),
                    content,
                  ],
                  const SizedBox(height: 24),
                  _QuestionNavigation(
                    question: _question,
                    answeredQuestions: _answers.keys,
                    onQuestionSelected: (question) =>
                        setState(() => _question = question),
                  ),
                  const SizedBox(height: 24),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: AppAction(
                      label: text.submitAttempt,
                      icon: Icons.check_rounded,
                      onPressed: () => _confirmSubmit(context),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _confirmSubmit(BuildContext context) async {
    final text = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(text.submitAttempt),
        content: Text(text.submitAttemptDescription),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(text.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(text.confirm),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) Navigator.pop(context);
  }
}

final class _TimerBadge extends StatelessWidget {
  const _TimerBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.errorContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppIcon(
              kind: AppIconKind.stopwatch,
              size: 17,
              color: colors.onErrorContainer,
            ),
            const SizedBox(width: 6),
            Text(label, style: TextStyle(color: colors.onErrorContainer)),
          ],
        ),
      ),
    );
  }
}

final class _BookletPreview extends StatelessWidget {
  const _BookletPreview();

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: SizedBox(
        height: 300,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: colors.primaryContainer,
              child: AppIcon(
                kind: AppIconKind.doc,
                size: 28,
                color: colors.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              text.questionBooklet,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(text.bookletPreviewDescription, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            TextButton.icon(
              onPressed: () {},
              icon: const AppIcon(kind: AppIconKind.external, size: 17),
              label: Text(text.openBooklet),
            ),
          ],
        ),
      ),
    );
  }
}

final class _AttemptContent extends StatelessWidget {
  const _AttemptContent({
    required this.question,
    required this.selectedAnswer,
    required this.onAnswerSelected,
  });

  final int question;
  final int? selectedAnswer;
  final ValueChanged<int> onAnswerSelected;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${text.question} $question',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            Text(
              text.demoQuestion,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 24),
            RadioGroup<int>(
              groupValue: selectedAnswer,
              onChanged: (value) {
                if (value != null) onAnswerSelected(value);
              },
              child: Column(
                children: List.generate(
                  4,
                  (option) => RadioListTile<int>(
                    value: option,
                    title: Text(_optionLabel(text, option)),
                    contentPadding: EdgeInsets.zero,
                  ),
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

final class _QuestionNavigation extends StatelessWidget {
  const _QuestionNavigation({
    required this.question,
    required this.answeredQuestions,
    required this.onQuestionSelected,
  });

  final int question;
  final Iterable<int> answeredQuestions;
  final ValueChanged<int> onQuestionSelected;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final answered = answeredQuestions.toSet();
    return Card(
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
                10,
                (index) => ChoiceChip(
                  label: Text('${index + 1}'),
                  selected: question == index + 1,
                  avatar: answered.contains(index + 1)
                      ? const AppIcon(kind: AppIconKind.check, size: 14)
                      : null,
                  onSelected: (_) => onQuestionSelected(index + 1),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
