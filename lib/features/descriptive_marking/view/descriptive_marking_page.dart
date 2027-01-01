import 'package:manabi/app/widgets/app_page_choice.dart';
import 'package:manabi/features/results/data/results_repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:manabi/app/l10n/app_localizations.dart';
import 'package:manabi/app/widgets/app_back_button.dart';
import 'package:manabi/features/authentication/cubit/authentication_cubit.dart';
import 'package:manabi/features/authentication/models/account_role.dart';
import 'package:manabi/features/authentication/view/access_denied_page.dart';
import 'package:manabi/features/descriptive_marking/cubit/marking_cubit.dart';
import 'package:manabi/features/descriptive_marking/logic/mark_rules.dart';
import 'package:manabi/features/descriptive_marking/models/written_submission.dart';
import 'package:manabi/features/descriptive_marking/data/descriptive_mark_repository.dart';

final class DescriptiveMarkingPage extends StatelessWidget {
  const DescriptiveMarkingPage({
    required this.examId,
    required this.title,
    super.key,
  });
  final String examId;
  final String title;
  @override
  Widget build(BuildContext context) {
    final session = context.select((AuthenticationCubit c) => c.state.session);
    if (session == null || !session.role.canMarkAnswers) {
      return const AccessDeniedPage();
    }
    return BlocProvider(
      key: ValueKey((session.userId, examId)),
      create: (context) => MarkingCubit(
        context.read<DescriptiveMarkRepository>(),
        organizerId: session.userId,
        results: context.read<ResultsRepository?>(),
        examId: examId,
      )..load(),
      child: MarkingView(title: title),
    );
  }
}

final class MarkingView extends StatelessWidget {
  const MarkingView({required this.title, super.key});
  final String title;
  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final state = context.watch<MarkingCubit>().state;
    final cubit = context.read<MarkingCubit>();
    final item = state.selected;
    return PopScope(
      canPop: state.drafts.isEmpty && !state.busy,
      onPopInvokedWithResult: (popped, _) async {
        if (popped || state.busy || state.drafts.isEmpty) return;
        final discard = await showDialog<bool>(
          context: context,
          builder: (dialog) => AlertDialog(
            title: Text(text.discardMarks),
            content: Text(text.discardMarkDetail),
            actions: [
              UiAction.quiet(
                onPressed: () => Navigator.pop(dialog, false),
                label: text.cancel,
              ),
              UiAction.primary(
                onPressed: () => Navigator.pop(dialog, true),
                label: text.discardEdits,
              ),
            ],
          ),
        );
        if (discard == true && context.mounted) Navigator.pop(context);
      },
      child: Scaffold(
        backgroundColor: UiTheme.of(context).colors.cream0,
        appBar: AppBar(
          leading: const AppBackButton(),
          title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1360),
              child: item == null
                  ? Center(
                      child: state.busy
                          ? const CircularProgressIndicator()
                          : SingleChildScrollView(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    state.issue == null
                                        ? text.noWrittenSubmissions
                                        : text.markFailure,
                                  ),
                                  const SizedBox(height: 16),
                                  UiAction.secondary(
                                    label: text.retry,
                                    onPressed: cubit.load,
                                  ),
                                ],
                              ),
                            ),
                    )
                  : _Queue(item: item),
            ),
          ),
        ),
      ),
    );
  }
}

String _participant(AppLocalizations text, WrittenSubmission item) =>
    switch (item.sampleNumber) {
      1 => text.demoParticipantOne,
      2 => text.demoParticipantTwo,
      _ => item.name,
    };

final class _Queue extends StatelessWidget {
  const _Queue({required this.item});
  final WrittenSubmission item;
  @override
  Widget build(BuildContext context) {
    final state = context.watch<MarkingCubit>().state;
    final text = AppLocalizations.of(context)!;
    final cubit = context.read<MarkingCubit>();
    final selector = UiSelect(
      label: text.participant,
      value: item.id,
      enabled: !state.busy,
      options: [
        for (final entry in state.items)
          UiSelectOption(
            value: entry.id,
            label:
                '${_participant(text, entry)} · ${state.drafts.containsKey(entry.id)
                    ? text.markDraft
                    : entry.score == null
                    ? text.awaitingMark
                    : text.markedLabel}',
          ),
      ],
      onChanged: (id) {
        if (id != item.id) {
          cubit.select(state.items.firstWhere((e) => e.id == id));
        }
      },
    );
    final form = _MarkForm(
      key: ValueKey((item.id, item.score, item.feedback)),
      item: item,
    );
    final viewer = _SubmittedPages(item: item);
    return LayoutBuilder(
      builder: (context, bounds) {
        final wide = bounds.maxWidth >= 920;
        final pad = wide ? 24.0 : 16.0;
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: pad),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 4,
                child: state.busy ? const LinearProgressIndicator() : null,
              ),
              if (!wide)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: selector,
                ),
              Expanded(
                child: wide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: UiSurface(
                              padding: const EdgeInsets.all(12),
                              child: viewer,
                            ),
                          ),
                          const SizedBox(width: 20),
                          SizedBox(
                            width: 360,
                            child: SingleChildScrollView(
                              child: UiSurface(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    selector,
                                    const SizedBox(height: 16),
                                    form,
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      )
                    : SingleChildScrollView(
                        padding: const EdgeInsets.only(bottom: 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (item.images.isEmpty)
                              Text(text.noAnswerPages)
                            else
                              SizedBox(
                                height: MediaQuery.sizeOf(context).height * .44,
                                child: viewer,
                              ),
                            const SizedBox(height: 12),
                            UiSurface(child: form),
                          ],
                        ),
                      ),
              ),
              if (wide) const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }
}

final class _SubmittedPages extends StatelessWidget {
  const _SubmittedPages({required this.item});
  final WrittenSubmission item;
  @override
  Widget build(BuildContext context) {
    final state = context.watch<MarkingCubit>().state;
    final cubit = context.read<MarkingCubit>();
    final text = AppLocalizations.of(context)!;
    if (item.images.isEmpty) return Center(child: Text(text.noAnswerPages));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            spacing: 8,
            children: [
              for (final i in item.images.asMap().keys)
                AppPageChoice(
                  label: '${text.answerPage} ${i + 1}',
                  selected: state.page == i,
                  onPressed: state.busy ? null : () => cubit.select(item, i),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: state.image == null
              ? state.busy
                    ? const Center(child: CircularProgressIndicator())
                    : const _ImageRetry()
              : InteractiveViewer(
                  key: ValueKey((item.id, item.images[state.page])),
                  maxScale: 5,
                  child: Image.memory(
                    state.image!,
                    width: double.infinity,
                    height: double.infinity,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => const _ImageRetry(),
                  ),
                ),
        ),
      ],
    );
  }
}

final class _ImageRetry extends StatelessWidget {
  const _ImageRetry();
  @override
  Widget build(BuildContext context) {
    final cubit = context.read<MarkingCubit>();
    final text = AppLocalizations.of(context)!;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(text.imageUnavailable),
          UiAction.secondary(
            label: text.retry,
            onPressed: () =>
                cubit.select(cubit.state.selected!, cubit.state.page),
          ),
        ],
      ),
    );
  }
}

final class _MarkForm extends StatelessWidget {
  const _MarkForm({required super.key, required this.item});
  final WrittenSubmission item;
  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final state = context.watch<MarkingCubit>().state;
    final cubit = context.read<MarkingCubit>();
    final draft = state.drafts[item.id];
    final enabled = !state.busy && !state.locked;
    final score = draft?.score ?? item.score ?? '';
    final feedback = draft?.feedback ?? item.feedback;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        UiText.h2(text.descriptiveMarkingTitle),
        const SizedBox(height: UiSpacing.sp3),
        UiText.small(
          '${text.markedLabel} · ${state.items.where((i) => i.score != null).length} / ${state.items.length}',
        ),
        if (state.items.isNotEmpty) ...[
          const SizedBox(height: UiSpacing.sp2),
          LinearProgressIndicator(
            value:
                state.items.where((i) => i.score != null).length /
                state.items.length,
          ),
        ],
        const SizedBox(height: UiSpacing.sp4),
        UiTextEntry(
          enabled: enabled,
          initialValue: score,
          onChanged: (s) => cubit.edit(score: s),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          label: text.scoreOutOfTwenty,
          leadingIcon: UiIconKind.star,
          error: state.issue == MarkIssue.invalidScore ? text.markRange : null,
        ),
        const SizedBox(height: 12),
        UiTextEntry(
          enabled: enabled,
          initialValue: feedback,
          onChanged: (s) => cubit.edit(feedback: s),
          minLines: 2,
          maxLines: 5,
          label: text.feedback,
          error: state.issue == MarkIssue.feedbackTooLong
              ? text.feedbackLimit
              : null,
        ),
        const SizedBox(height: 12),
        Semantics(
          liveRegion: true,
          child: Text(
            state.locked
                ? text.resultsReleased
                : state.issue == MarkIssue.unavailable
                ? text.markFailure
                : state.event == MarkEvent.saved
                ? text.markSaved
                : draft != null
                ? text.markDraft
                : '',
          ),
        ),
        if (!state.locked) ...[
          const SizedBox(height: 8),
          UiAction.primary(
            label: state.issue == MarkIssue.unavailable
                ? text.retry
                : text.saveMark,
            leadingIcon: UiIconKind.check,
            onPressed: !enabled || state.issue == MarkIssue.image
                ? null
                : () => cubit.save(score, feedback),
          ),
        ],
      ],
    );
  }
}
