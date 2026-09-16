import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ui_kit/ui_kit.dart';

import 'package:azmoon_saz/app/l10n/app_localizations.dart';
import 'package:azmoon_saz/app/widgets/app_back_button.dart';
import 'package:azmoon_saz/core/network/api_models.dart';
import 'package:azmoon_saz/features/authentication/cubit/authentication_cubit.dart';
import 'package:azmoon_saz/features/descriptive_marking/data/local_descriptive_mark_repository.dart';
import 'package:azmoon_saz/features/descriptive_marking/data/descriptive_mark_repository.dart';

final class DescriptiveMarkingPage extends StatefulWidget {
  const DescriptiveMarkingPage({super.key, this.examId = 'descriptive-demo'});

  final String examId;

  @override
  State<DescriptiveMarkingPage> createState() => _DescriptiveMarkingPageState();
}

final class _DescriptiveMarkingPageState extends State<DescriptiveMarkingPage> {
  final _scoreController = TextEditingController();
  final _feedbackController = TextEditingController();
  String _participant = 'participant-1';
  List<ApiDescriptiveAttempt> _attempts = const [];
  late final DescriptiveMarkRepository _repository;
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    _repository = context.read<DescriptiveMarkRepository>();
    _loadAttempts();
  }

  Future<void> _loadAttempts() async {
    try {
      final attempts = await _repository.list(examId: widget.examId);
      if (!mounted) return;
      setState(() {
        _attempts = attempts;
        if (attempts.isNotEmpty) _participant = attempts.first.id;
      });
    } on Object {
      // Local/demo repositories intentionally have no server attempt list.
    }
  }

  @override
  void dispose() {
    _scoreController.dispose();
    _feedbackController.dispose();
    super.dispose();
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
        title: UiText.h2(text.descriptiveMarking),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              24,
              24,
              24,
              24 + MediaQuery.viewPaddingOf(context).bottom,
            ),
            children: [
              UiText.h1(text.descriptiveMarkingTitle),
              const SizedBox(height: 8),
              UiText.body(text.descriptiveMarkingDescription),
              const SizedBox(height: 24),
              UiSelect(
                label: text.participant,
                value: _participant,
                options: _attempts.isEmpty
                    ? [
                        UiSelectOption(
                          value: 'participant-1',
                          label: text.demoParticipantOne,
                        ),
                        UiSelectOption(
                          value: 'participant-2',
                          label: text.demoParticipantTwo,
                        ),
                      ]
                    : [
                        for (final attempt in _attempts)
                          UiSelectOption(
                            value: attempt.id,
                            label: attempt.studentDisplayName,
                          ),
                      ],
                onChanged: (value) => setState(() => _participant = value),
              ),
              const SizedBox(height: 16),
              _AnswerImagePreview(
                attempt: _selectedAttempt,
                repository: _repository,
              ),
              const SizedBox(height: 24),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: UiTextEntry(
                      controller: _scoreController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      label: text.scoreOutOfTwenty,
                      leadingIcon: UiIconKind.star,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: UiTextEntry(
                      controller: _feedbackController,
                      minLines: 1,
                      maxLines: 3,
                      label: text.feedback,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              UiAction.primary(
                label: text.saveMark,
                leadingIcon: UiIconKind.check,
                onPressed: () => _saveMark(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _saveMark(BuildContext context) async {
    final score = double.tryParse(_scoreController.text.trim());
    final session = context.read<AuthenticationCubit>().state.session;
    if (session == null) return;
    if (score == null || score < 0 || score > 20) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.invalidScore)),
      );
      return;
    }
    final repository = _repository;
    if (repository is LocalDescriptiveMarkRepository) {
      await repository.save(
        examId: widget.examId,
        organizerId: session.userId,
        participantId: _participant,
        score: score,
        feedback: _feedbackController.text.trim(),
      );
    } else {
      await _repository.mark(
        attemptId: _participant,
        score: score,
        feedback: _feedbackController.text.trim(),
      );
    }
    if (context.mounted) _showSavedMessage(context);
  }

  ApiDescriptiveAttempt? get _selectedAttempt {
    for (final attempt in _attempts) {
      if (attempt.id == _participant) return attempt;
    }
    return null;
  }

  void _showSavedMessage(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text.markSaved)));
  }
}

final class _AnswerImagePreview extends StatelessWidget {
  const _AnswerImagePreview({required this.attempt, required this.repository});
  final ApiDescriptiveAttempt? attempt;
  final DescriptiveMarkRepository repository;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final image = attempt?.images.isNotEmpty == true
        ? attempt!.images.first
        : null;
    return UiSurface(
      height: 260,
      child: image == null
          ? Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const UiIcon(kind: UiIconKind.image, size: 42),
                const SizedBox(height: 12),
                UiText.body(text.answerImagePreview),
                const SizedBox(height: 4),
                UiText.small(text.demoImageName),
              ],
            )
          : FutureBuilder(
              future: repository.downloadImage(
                attemptId: attempt!.id,
                imageId: image.id,
              ),
              builder: (context, snapshot) => snapshot.hasData
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.memory(snapshot.data!, fit: BoxFit.contain),
                    )
                  : const Center(child: CircularProgressIndicator()),
            ),
    );
  }
}
