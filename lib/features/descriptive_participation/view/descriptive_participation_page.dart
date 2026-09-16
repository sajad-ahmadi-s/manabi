import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ui_kit/ui_kit.dart';

import 'package:azmoon_saz/app/l10n/app_localizations.dart';
import 'package:azmoon_saz/app/widgets/app_back_button.dart';
import 'package:azmoon_saz/features/authentication/cubit/authentication_cubit.dart';
import 'package:azmoon_saz/features/descriptive_participation/data/local_descriptive_repository.dart';

final class DescriptiveParticipationPage extends StatefulWidget {
  const DescriptiveParticipationPage({
    this.examId = 'descriptive-demo',
    this.title,
    super.key,
  });

  final String examId;
  final String? title;

  @override
  State<DescriptiveParticipationPage> createState() =>
      _DescriptiveParticipationPageState();
}

final class _DescriptiveParticipationPageState
    extends State<DescriptiveParticipationPage> {
  final List<String> _answerPages = [];
  late final DescriptiveRepository _repository;
  String? _ownerId;
  bool _loaded = false;
  bool _submitted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    _repository = context.read<DescriptiveRepository>();
    _ownerId = context.read<AuthenticationCubit>().state.session?.userId;
    _restoreAttempt();
  }

  Future<void> _restoreAttempt() async {
    final ownerId = _ownerId;
    if (ownerId == null) return;
    final attempt = await _repository.read(
      ownerId: ownerId,
      examId: widget.examId,
    );
    if (!mounted) return;
    setState(() {
      _answerPages
        ..clear()
        ..addAll(attempt.pages.map((page) => page.name));
      _submitted = attempt.submitted;
    });
  }

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final theme = UiTheme.of(context);
    return Scaffold(
      backgroundColor: theme.colors.cream0,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: const AppBackButton(),
        backgroundColor: theme.colors.cream0,
        surfaceTintColor: const Color(0x00000000),
        title: UiText.h2(widget.title ?? text.descriptiveExam),
        actions: [
          _TimeBadge(label: text.demoTimer),
          const SizedBox(width: 16),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 860),
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              24,
              24,
              24,
              24 + MediaQuery.viewPaddingOf(context).bottom,
            ),
            children: [
              UiText.h1(text.descriptiveTitle),
              const SizedBox(height: 8),
              UiText.body(text.descriptiveDescription),
              const SizedBox(height: 24),
              const _BookletCard(),
              const SizedBox(height: 24),
              _AnswerPagesCard(
                pages: _answerPages,
                onAddPage: _addPage,
                onRemovePage: _removePage,
              ),
              const SizedBox(height: 24),
              UiAction.primary(
                label: text.submitDescriptiveAnswers,
                leadingIcon: UiIconKind.check,
                onPressed: _answerPages.isEmpty || _submitted ? null : _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _addPage() async {
    final ownerId = _ownerId;
    if (ownerId == null || _submitted) return;
    try {
      final attempt = await _repository.pickAndAddImage(
        ownerId: ownerId,
        examId: widget.examId,
      );
      if (!mounted || attempt == null) return;
      setState(() {
        _answerPages
          ..clear()
          ..addAll(attempt.pages.map((page) => page.name));
      });
    } on DescriptiveStorageFailure catch (error) {
      if (!mounted) return;
      final text = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error.code == 'image_too_large'
                ? text.imageTooLarge
                : text.invalidImage,
          ),
        ),
      );
    }
  }

  Future<void> _removePage(int index) async {
    final ownerId = _ownerId;
    if (ownerId == null || _submitted) return;
    final attempt = await _repository.removeImage(
      ownerId: ownerId,
      examId: widget.examId,
      index: index,
    );
    if (!mounted) return;
    setState(() {
      _answerPages
        ..clear()
        ..addAll(attempt.pages.map((page) => page.name));
    });
  }

  Future<void> _submit() async {
    final ownerId = _ownerId;
    if (ownerId == null) return;
    await _repository.submit(ownerId: ownerId, examId: widget.examId);
    if (!mounted) return;
    setState(() => _submitted = true);
    _showSubmittedMessage(context);
  }

  void _showSubmittedMessage(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(text.descriptiveSubmitted)));
  }
}

final class _TimeBadge extends StatelessWidget {
  const _TimeBadge({required this.label});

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
            UiIcon(
              kind: UiIconKind.stopwatch,
              size: 17,
              color: colors.onErrorContainer,
            ),
            const SizedBox(width: 6),
            UiText.body(label, color: colors.onErrorContainer),
          ],
        ),
      ),
    );
  }
}

final class _BookletCard extends StatelessWidget {
  const _BookletCard();

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    return UiSurface(
      variant: UiSurfaceVariant.row,
      child: Row(
        children: [
          const UiIcon(kind: UiIconKind.doc, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                UiText.h3(text.questionBooklet),
                UiText.body(text.bookletPreviewDescription),
              ],
            ),
          ),
          const UiIcon(kind: UiIconKind.external),
        ],
      ),
    );
  }
}

final class _AnswerPagesCard extends StatelessWidget {
  const _AnswerPagesCard({
    required this.pages,
    required this.onAddPage,
    required this.onRemovePage,
  });

  final List<String> pages;
  final VoidCallback onAddPage;
  final ValueChanged<int> onRemovePage;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    return UiSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          UiText.h3(text.answerPages),
          const SizedBox(height: 6),
          UiText.body(text.answerPagesDescription),
          const SizedBox(height: 16),
          if (pages.isEmpty)
            _EmptyPages(onAddPage: onAddPage)
          else
            ...pages.asMap().entries.map(
              (entry) => _PageRow(
                pageNumber: entry.key + 1,
                onRemove: () => onRemovePage(entry.key),
              ),
            ),
          const SizedBox(height: 12),
          UiAction.secondary(
            label: text.addAnswerPage,
            leadingIcon: UiIconKind.plus,
            onPressed: onAddPage,
          ),
        ],
      ),
    );
  }
}

final class _EmptyPages extends StatelessWidget {
  const _EmptyPages({required this.onAddPage});

  final VoidCallback onAddPage;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    return UiPressable(
      onTap: onAddPage,
      variant: UiPressableVariant.surface,
      child: UiSurface(
        variant: UiSurfaceVariant.row,
        child: Column(
          children: [
            const UiIcon(kind: UiIconKind.image, size: 28),
            const SizedBox(height: 10),
            UiText.body(text.noAnswerPages),
          ],
        ),
      ),
    );
  }
}

final class _PageRow extends StatelessWidget {
  const _PageRow({required this.pageNumber, required this.onRemove});

  final int pageNumber;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    return UiSurface(
      variant: UiSurfaceVariant.row,
      child: Row(
        children: [
          const UiIcon(kind: UiIconKind.image, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                UiText.body('${text.answerPage} $pageNumber'),
                UiText.small(text.demoImageName),
              ],
            ),
          ),
          UiIconButton(
            tooltip: text.removeAnswerPage,
            onPressed: onRemove,
            icon: UiIconKind.trash,
            size: 32,
          ),
        ],
      ),
    );
  }
}
