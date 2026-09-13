import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/widgets/app_back_button.dart';
import '../../../app/widgets/app_icon.dart';
import '../../authentication/cubit/authentication_cubit.dart';
import '../data/local_descriptive_repository.dart';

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
            padding: const EdgeInsets.all(24),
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
    ).showSnackBar(SnackBar(content: Text(text.descriptiveSubmittedDemo)));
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

final class _BookletCard extends StatelessWidget {
  const _BookletCard();

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          backgroundColor: colors.primaryContainer,
          child: AppIcon(
            kind: AppIconKind.doc,
            color: colors.onPrimaryContainer,
          ),
        ),
        title: Text(text.questionBooklet),
        subtitle: Text(text.bookletPreviewDescription),
        trailing: const AppIcon(kind: AppIconKind.external),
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
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              text.answerPages,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(text.answerPagesDescription),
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
            OutlinedButton.icon(
              onPressed: onAddPage,
              icon: const AppIcon(kind: AppIconKind.plus, size: 18),
              label: Text(text.addAnswerPage),
            ),
          ],
        ),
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
    final colors = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onAddPage,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 28),
        decoration: BoxDecoration(
          color: colors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: colors.outlineVariant),
        ),
        child: Column(
          children: [
            AppIcon(
              kind: AppIconKind.image,
              size: 28,
              color: colors.onSurfaceVariant,
            ),
            const SizedBox(height: 10),
            Text(text.noAnswerPages),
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
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const AppIcon(kind: AppIconKind.image),
      title: Text('${text.answerPage} $pageNumber'),
      subtitle: Text(text.demoImageName),
      trailing: IconButton(
        tooltip: text.removeAnswerPage,
        onPressed: onRemove,
        icon: const AppIcon(kind: AppIconKind.trash),
      ),
    );
  }
}
