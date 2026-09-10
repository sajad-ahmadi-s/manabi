import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/widgets/app_action.dart';
import '../../../app/widgets/app_icon.dart';
import '../../authentication/cubit/authentication_cubit.dart';
import '../../authentication/view/access_denied_page.dart';
import '../../authentication/models/account_role.dart';
import '../data/local_attempt_repository.dart';
import '../../exam_creation/data/local_file_storage_repository.dart';
import '../../exam_creation/data/pdf_opener.dart';
import '../../results/data/local_results_repository.dart';

final class ExamParticipationPage extends StatefulWidget {
  const ExamParticipationPage({
    super.key,
    this.examId = 'algebra-final',
    this.examOwnerId,
    this.bookletFileId,
    this.questionCount = 10,
    this.durationMinutes = 45,
    this.isPreview = false,
  });

  final String examId;
  final String? examOwnerId;
  final String? bookletFileId;
  final int questionCount;
  final int durationMinutes;
  final bool isPreview;

  @override
  State<ExamParticipationPage> createState() => _ExamParticipationPageState();
}

final class _ExamParticipationPageState extends State<ExamParticipationPage>
    with WidgetsBindingObserver {
  int _question = 1;
  final Map<int, int> _answers = {};
  late final LocalAttemptRepository _repository;
  String? _attemptId;
  DateTime? _deadlineAt;
  Timer? _timer;
  Duration _remaining = const Duration(minutes: 45);
  bool _ready = false;
  bool _locked = false;
  bool _saving = false;
  bool _accessDenied = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ready) return;
    _ready = true;
    final session = context.read<AuthenticationCubit>().state.session;
    if (session == null ||
        (session.role == AccountRole.organizer && !widget.isPreview)) {
      _accessDenied = true;
      return;
    }
    _repository = LocalAttemptRepository(SharedPreferencesAsync());
    unawaited(_restoreAttempt());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _syncTimer();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_accessDenied) return const AccessDeniedPage();
    final text = AppLocalizations.of(context)!;
    if (_attemptId == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(text.demoExamName),
        actions: [
          if (_saving)
            const Padding(
              padding: EdgeInsetsDirectional.only(end: 12),
              child: SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          _TimerBadge(label: _timerLabel),
          const SizedBox(width: 16),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 840;
          final content = _AttemptContent(
            question: _question,
            selectedAnswer: _answers[_question],
            onAnswerSelected: _saveAnswer,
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
                        SizedBox(
                          width: 300,
                          child: _BookletPreview(onOpen: _openBooklet),
                        ),
                      ],
                    )
                  else ...[
                    _BookletPreview(onOpen: _openBooklet),
                    const SizedBox(height: 16),
                    content,
                  ],
                  const SizedBox(height: 24),
                  _QuestionNavigation(
                    questionCount: widget.questionCount,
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
                      onPressed: _locked ? null : () => _confirmSubmit(context),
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

  String get _timerLabel {
    final minutes = _remaining.inMinutes.toString().padLeft(2, '0');
    final seconds = (_remaining.inSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  Future<void> _restoreAttempt() async {
    final session = context.read<AuthenticationCubit>().state.session;
    if (session == null) return;
    final attempt = await _repository.startOrRestore(
      ownerId: session.userId,
      examId: widget.examId,
      duration: Duration(minutes: widget.durationMinutes),
    );
    if (!mounted) return;
    setState(() {
      _attemptId = attempt.id;
      _deadlineAt = attempt.deadlineAt;
      _answers
        ..clear()
        ..addAll(
          attempt.answers.map(
            (question, answer) => MapEntry(int.parse(question), answer),
          ),
        );
      _locked = attempt.status != LocalAttemptStatus.inProgress;
      final remaining = attempt.deadlineAt.difference(DateTime.now().toUtc());
      _remaining = remaining.isNegative ? Duration.zero : remaining;
    });
    if (!_locked) _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final deadline = _deadlineAt;
      if (deadline == null) return;
      final remaining = deadline.difference(DateTime.now().toUtc());
      if (remaining.isNegative || remaining == Duration.zero) {
        _timer?.cancel();
        if (mounted) setState(() => _remaining = Duration.zero);
        return;
      }
      if (mounted) setState(() => _remaining = remaining);
    });
  }

  void _syncTimer() {
    final deadline = _deadlineAt;
    if (deadline == null || _locked) return;
    final remaining = deadline.difference(DateTime.now().toUtc());
    if (mounted) {
      setState(
        () => _remaining = remaining.isNegative ? Duration.zero : remaining,
      );
    }
    if (remaining.isNegative || remaining == Duration.zero) {
      _timer?.cancel();
      return;
    }
    _startTimer();
  }

  Future<void> _saveAnswer(int answer) async {
    final attemptId = _attemptId;
    if (attemptId == null || _locked) return;
    setState(() {
      _answers[_question] = answer;
      _saving = true;
    });
    try {
      await _repository.saveAnswer(
        attemptId: attemptId,
        question: _question,
        option: answer,
      );
    } on AttemptFailure {
      if (mounted) _showAttemptMessage(context);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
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
    if (confirmed != true || !context.mounted) return;
    final attemptId = _attemptId;
    if (attemptId == null) return;
    final session = context.read<AuthenticationCubit>().state.session;
    try {
      await _repository.submit(attemptId: attemptId);
      if (session != null && !widget.isPreview) {
        await LocalResultsRepository(
          SharedPreferencesAsync(),
        ).saveObjectiveResult(
          ownerId: session.userId,
          examOwnerId: widget.examOwnerId ?? session.userId,
          examId: widget.examId,
          answers: _answers,
          questionCount: widget.questionCount,
        );
      }
      if (context.mounted) Navigator.pop(context);
    } on AttemptFailure {
      if (context.mounted) _showAttemptMessage(context);
    }
  }

  Future<void> _openBooklet() async {
    final fileId = widget.bookletFileId;
    final session = context.read<AuthenticationCubit>().state.session;
    if (fileId == null || session == null) return;
    final bytes = await LocalFileStorageRepository(SharedPreferencesAsync())
        .readBytesForOwner(
          ownerId: widget.examOwnerId ?? session.userId,
          fileId: fileId,
        );
    if (bytes == null || !mounted) return;
    final opened = await openPdfBytes(bytes, fileName: 'exam-booklet.pdf');
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.openBooklet)),
      );
    }
  }

  void _showAttemptMessage(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(text.attemptDeadlinePassed)));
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
  const _BookletPreview({required this.onOpen});

  final VoidCallback onOpen;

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
              onPressed: onOpen,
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
            Column(
              children: List.generate(
                4,
                (option) => _AnswerChoice(
                  label: _optionLabel(text, option),
                  selected: selectedAnswer == option,
                  onTap: () => onAnswerSelected(option),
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
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              _AnswerChoiceIndicator(selected: selected),
              const SizedBox(width: 12),
              Expanded(child: Text(label)),
            ],
          ),
        ),
      ),
    );
  }
}

final class _AnswerChoiceIndicator extends StatelessWidget {
  const _AnswerChoiceIndicator({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? colors.primary : colors.outline,
          width: selected ? 7 : 2,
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
                questionCount,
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
