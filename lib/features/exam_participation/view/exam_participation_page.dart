import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ui_kit/ui_kit.dart';

import 'package:azmoon_saz/app/l10n/app_localizations.dart';
import 'package:azmoon_saz/app/widgets/app_back_button.dart';
import 'package:azmoon_saz/app/widgets/app_action.dart';
import 'package:azmoon_saz/app/widgets/app_icon.dart';
import 'package:azmoon_saz/app/widgets/app_modal.dart';
import 'package:azmoon_saz/features/authentication/cubit/authentication_cubit.dart';
import 'package:azmoon_saz/features/exam_creation/data/local_file_storage_repository.dart';
import 'package:azmoon_saz/features/authentication/view/access_denied_page.dart';
import 'package:azmoon_saz/features/authentication/models/account_role.dart';
import 'package:azmoon_saz/features/exam_participation/data/attempt_repository.dart';
import 'package:azmoon_saz/features/exam_participation/data/local_attempt_repository.dart';
import 'package:azmoon_saz/features/exam_participation/models/attempt_record.dart';
import 'package:azmoon_saz/features/exam_participation/widgets/in_app_exam_pdf_viewer.dart';
import 'package:azmoon_saz/features/results/data/local_results_repository.dart';
import 'package:azmoon_saz/features/results/view/exam_results_page.dart';

final class ExamParticipationPage extends StatefulWidget {
  const ExamParticipationPage({
    super.key,
    this.examId = 'algebra-final',
    this.examOwnerId,
    this.title,
    this.bookletFileId,
    this.questionCount = 10,
    this.durationMinutes = 45,
    this.isPreview = false,
    this.practice = false,
  });

  final String examId;
  final String? examOwnerId;
  final String? title;
  final String? bookletFileId;
  final int questionCount;
  final int durationMinutes;
  final bool isPreview;
  final bool practice;

  @override
  State<ExamParticipationPage> createState() => _ExamParticipationPageState();
}

final class _ExamParticipationPageState extends State<ExamParticipationPage>
    with WidgetsBindingObserver {
  int _question = 1;
  final Map<int, int> _answers = {};
  late final AttemptRepository _repository;
  String? _attemptId;
  DateTime? _deadlineAt;
  int _revision = 0;
  Timer? _timer;
  Duration _remaining = const Duration(minutes: 45);
  bool _ready = false;
  bool _locked = false;
  bool _saving = false;
  bool _accessDenied = false;
  Uint8List? _bookletData;
  bool _bookletVisible = false;
  bool _bookletLoading = false;
  AttemptFailure? _loadFailure;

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
    _repository = widget.isPreview
        ? LocalAttemptRepository(SharedPreferencesAsync())
        : context.read<AttemptRepository>();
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
    if (_loadFailure case final AttemptFailure failure) {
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
          message: _messageFor(text, failure),
          onRetry: _restoreAttempt,
        ),
      );
    }
    if (_attemptId == null) {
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
          final booklet = _bookletData;
          final content = _AttemptContent(
            question: _question,
            selectedAnswer: _answers[_question],
            onAnswerSelected: _saving ? null : _saveAnswer,
          );
          final page = Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1180),
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  wide ? 32 : 20,
                  wide ? 32 : 20,
                  wide ? 32 : 20,
                  (wide ? 32 : 20) +
                      MediaQuery.viewPaddingOf(context).bottom +
                      (_bookletVisible ? 104 : 0),
                ),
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
                    child: UiAction.primary(
                      label: text.submitAttempt,
                      leadingIcon: UiIconKind.check,
                      onPressed: _locked || _saving
                          ? null
                          : () => _confirmSubmit(context),
                    ),
                  ),
                ],
              ),
            ),
          );
          return Stack(
            children: [
              page,
              if (_bookletVisible)
                Positioned.fill(
                  child: InAppExamPdfViewer(
                    bytes: booklet,
                    title: text.questionBooklet,
                    loading: _bookletLoading,
                    onClose: () => setState(() => _bookletVisible = false),
                  ),
                ),
            ],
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
    try {
      final attempt = await _repository.startOrRestore(
        ownerId: session.userId,
        examId: widget.examId,
        duration: Duration(minutes: widget.durationMinutes),
        practice: widget.practice,
      );
      if (!mounted) return;
      setState(() {
        _attemptId = attempt.id;
        _deadlineAt = attempt.deadlineAt;
        _answers
          ..clear()
          ..addAll(attempt.answers);
        _revision = attempt.revision;
        _locked = attempt.status != AttemptStatus.inProgress;
        _loadFailure = null;
        final remaining = attempt.deadlineAt.difference(DateTime.now().toUtc());
        _remaining = remaining.isNegative ? Duration.zero : remaining;
      });
      unawaited(_preloadBooklet());
      if (!_locked) _startTimer();
    } on AttemptFailure catch (error) {
      if (mounted) setState(() => _loadFailure = error);
    } on Object {
      if (mounted) {
        setState(() => _loadFailure = const AttemptRemoteFailure());
      }
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final deadline = _deadlineAt;
      if (deadline == null) return;
      final remaining = deadline.difference(DateTime.now().toUtc());
      if (remaining.isNegative || remaining == Duration.zero) {
        _timer?.cancel();
        if (mounted) {
          setState(() {
            _remaining = Duration.zero;
            _locked = true;
          });
        }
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
    final previousAnswer = _answers[_question];
    final previousRevision = _revision;
    setState(() {
      _answers[_question] = answer;
      _saving = true;
    });
    try {
      final saved = await _repository.saveAnswer(
        attemptId: attemptId,
        question: _question,
        option: answer,
        expectedRevision: previousRevision,
      );
      if (mounted) {
        setState(() {
          _revision = saved.revision;
          _answers
            ..clear()
            ..addAll(saved.answers);
        });
      }
    } on AttemptFailure catch (error) {
      if (mounted) {
        setState(() {
          if (previousAnswer == null) {
            _answers.remove(_question);
          } else {
            _answers[_question] = previousAnswer;
          }
        });
      }
      if (error is AttemptStaleRevisionFailure) await _restoreAttempt();
      if (mounted) _showAttemptMessage(context, error);
    } on Object {
      if (mounted) {
        _showAttemptMessage(context, const AttemptRemoteFailure());
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _confirmSubmit(BuildContext context) async {
    final text = AppLocalizations.of(context)!;
    final confirmed = await showAppDialog<bool>(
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
      final submitted = await _repository.submit(attemptId: attemptId);
      if (session != null && !widget.isPreview && !_repository.isServerBacked) {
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
      if (mounted) {
        setState(() {
          _revision = submitted.revision;
          _locked = true;
        });
      }
      if (context.mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => ExamResultsPage(
              examId: widget.examId,
              attemptId: _repository.isServerBacked ? submitted.id : null,
              examTitle: widget.title,
            ),
          ),
        );
      }
    } on AttemptFailure catch (error) {
      if (context.mounted) _showAttemptMessage(context, error);
    } on Object {
      if (context.mounted) {
        _showAttemptMessage(context, const AttemptRemoteFailure());
      }
    }
  }

  Future<void> _openBooklet() async {
    if (!mounted) return;
    setState(() => _bookletVisible = true);
    if (_bookletData != null || _bookletLoading) return;
    await _preloadBooklet();
  }

  Future<void> _preloadBooklet() async {
    if (_bookletData != null || _bookletLoading) return;
    if (mounted) setState(() => _bookletLoading = true);
    try {
      final bytes = await _bookletBytes();
      if (bytes != null && mounted) setState(() => _bookletData = bytes);
    } on AttemptFailure catch (error) {
      if (mounted) _showAttemptMessage(context, error);
    } on FileStorageFailure {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.networkUnavailable),
          ),
        );
      }
    } on Object {
      if (mounted) {
        _showAttemptMessage(context, const AttemptRemoteFailure());
      }
    } finally {
      if (mounted) setState(() => _bookletLoading = false);
    }
  }

  Future<Uint8List?> _bookletBytes() async {
    if (_repository.isServerBacked) {
      final attemptID = _attemptId;
      if (attemptID == null) return null;
      return _repository.readBooklet(attemptId: attemptID);
    }
    final fileID = widget.bookletFileId;
    final session = context.read<AuthenticationCubit>().state.session;
    if (fileID == null || session == null) return null;
    return context.read<FileStorageRepository>().readBytesForOwner(
      ownerId: widget.examOwnerId ?? session.userId,
      fileId: fileID,
    );
  }

  void _showAttemptMessage(BuildContext context, AttemptFailure failure) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_messageFor(AppLocalizations.of(context)!, failure)),
      ),
    );
  }

  String _messageFor(AppLocalizations text, AttemptFailure failure) =>
      switch (failure) {
        AttemptStaleRevisionFailure() => text.attemptChanged,
        AttemptExamUnavailableFailure() => text.examCodeUnavailable,
        AttemptRemoteFailure() => text.networkUnavailable,
        _ => text.attemptDeadlinePassed,
      };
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
      style: TextStyle(
        color: theme.colors.ink0,
        fontFamily: isRtl
            ? UiTypography.rtlFontFamily
            : UiTypography.interTightFontFamily,
        package: UiTypography.fontPackage,
        fontSize: 18,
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
  final ValueChanged<int>? onAnswerSelected;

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
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 16),
            Text(
              text.demoQuestion,
              style: Theme.of(context).textTheme.titleMedium,
            ),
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
