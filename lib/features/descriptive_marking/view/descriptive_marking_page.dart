import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/widgets/app_back_button.dart';
import '../../../app/widgets/app_action.dart';
import '../../../app/widgets/app_icon.dart';
import '../../../core/network/api_models.dart';
import '../../authentication/cubit/authentication_cubit.dart';
import '../data/local_descriptive_mark_repository.dart';
import '../data/descriptive_mark_repository.dart';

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
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: const AppBackButton(),
        title: Text(text.descriptiveMarking),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(
                text.descriptiveMarkingTitle,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(text.descriptiveMarkingDescription),
              const SizedBox(height: 24),
              DropdownButtonFormField<String>(
                initialValue: _participant,
                decoration: InputDecoration(labelText: text.participant),
                items: _attempts.isEmpty
                    ? [
                        DropdownMenuItem(
                          value: 'participant-1',
                          child: Text(text.demoParticipantOne),
                        ),
                        DropdownMenuItem(
                          value: 'participant-2',
                          child: Text(text.demoParticipantTwo),
                        ),
                      ]
                    : [
                        for (final attempt in _attempts)
                          DropdownMenuItem(
                            value: attempt.id,
                            child: Text(attempt.studentDisplayName),
                          ),
                      ],
                onChanged: (value) => setState(() {
                  if (value != null) _participant = value;
                }),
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
                    child: TextField(
                      controller: _scoreController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: text.scoreOutOfTwenty,
                        prefixIcon: const AppIcon(kind: AppIconKind.star),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextField(
                      controller: _feedbackController,
                      minLines: 1,
                      maxLines: 3,
                      decoration: InputDecoration(labelText: text.feedback),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: AppAction(
                  label: text.saveMark,
                  icon: Icons.check_rounded,
                  onPressed: () => _saveMark(context),
                ),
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
      ..showSnackBar(SnackBar(content: Text(text.markSavedDemo)));
  }
}

final class _AnswerImagePreview extends StatelessWidget {
  const _AnswerImagePreview({required this.attempt, required this.repository});
  final ApiDescriptiveAttempt? attempt;
  final DescriptiveMarkRepository repository;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final image = attempt?.images.isNotEmpty == true
        ? attempt!.images.first
        : null;
    return Container(
      height: 260,
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: image == null
          ? Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AppIcon(
                  kind: AppIconKind.image,
                  size: 42,
                  color: colors.onSurfaceVariant,
                ),
                const SizedBox(height: 12),
                Text(text.answerImagePreview),
                const SizedBox(height: 4),
                Text(
                  text.demoImageName,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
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
