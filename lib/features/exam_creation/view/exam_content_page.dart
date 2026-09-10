import 'package:flutter/material.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/widgets/app_action.dart';
import '../../../app/widgets/app_icon.dart';

final class ExamContentPage extends StatefulWidget {
  const ExamContentPage({super.key});

  @override
  State<ExamContentPage> createState() => _ExamContentPageState();
}

final class _ExamContentPageState extends State<ExamContentPage> {
  bool _bookletAttached = false;
  final Map<int, int> _answers = {};

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(text.contentSetup),
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const AppIcon(kind: AppIconKind.right),
        ),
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
                  onTap: () => setState(() => _bookletAttached = true),
                ),
                const SizedBox(height: 28),
                Text(
                  text.answerKey,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 6),
                Text(text.answerKeyDescription),
                const SizedBox(height: 16),
                _AnswerKeyGrid(
                  answers: _answers,
                  onChanged: (question, option) =>
                      setState(() => _answers[question] = option),
                ),
                const SizedBox(height: 28),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: AppAction(
                    label: text.saveContent,
                    icon: Icons.check_rounded,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

final class _BookletCard extends StatelessWidget {
  const _BookletCard({required this.attached, required this.onTap});

  final bool attached;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsetsDirectional.fromSTEB(20, 12, 16, 12),
        leading: CircleAvatar(
          backgroundColor: colors.primaryContainer,
          child: AppIcon(
            kind: attached ? AppIconKind.check : AppIconKind.upload,
            color: colors.onPrimaryContainer,
          ),
        ),
        title: Text(attached ? text.bookletAttached : text.uploadBooklet),
        subtitle: Text(
          attached ? text.demoBookletName : text.bookletDescription,
        ),
        trailing: const AppIcon(kind: AppIconKind.left),
      ),
    );
  }
}

final class _AnswerKeyGrid extends StatelessWidget {
  const _AnswerKeyGrid({required this.answers, required this.onChanged});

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
            6,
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
