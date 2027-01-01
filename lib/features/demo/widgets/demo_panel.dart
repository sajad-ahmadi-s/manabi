import 'package:manabi/app/widgets/app_action.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:manabi/features/demo/logic/classroom.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:manabi/app/l10n/app_localizations.dart';
import 'package:manabi/features/demo/cubit/demo_cubit.dart';
import 'package:manabi/features/authentication/models/account_role.dart';
import 'package:manabi/features/dashboard/cubit/dashboard_cubit.dart';
import 'package:manabi/features/exam_participation/view/exam_code_page.dart';

final class DemoEntry extends StatelessWidget {
  const DemoEntry({super.key, this.enabled = true});
  final bool enabled;
  @override
  Widget build(BuildContext context) {
    final demo = context.read<DemoCubit?>();
    if (demo == null) return const SizedBox.shrink();
    final text = AppLocalizations.of(context)!;
    return BlocBuilder<DemoCubit, DemoState>(
      builder: (context, state) => Column(
        children: [
          AppAction(
            variant: AppActionVariant.secondary,
            icon: UiIconKind.book,
            onPressed: !enabled || state.busy
                ? null
                : () => demo.enter(AccountRole.organizer),
            label: text.demoEnter,
          ),
          if (state.status == DemoStatus.error) Text(text.demoError),
        ],
      ),
    );
  }
}

final class DemoPanel extends StatelessWidget {
  const DemoPanel({super.key});
  @override
  Widget build(BuildContext context) {
    final demo = context.read<DemoCubit>();
    final text = AppLocalizations.of(context)!;
    return BlocBuilder<DemoCubit, DemoState>(
      builder: (context, state) {
        final organizer = state.role == AccountRole.organizer;
        final colors = UiTheme.of(context).colors;
        return UiSurface(
          padding: const EdgeInsets.all(UiSpacing.sp4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: UiSpacing.sp3,
                runSpacing: UiSpacing.sp2,
                children: [
                  UiText.h3(organizer ? text.demoTeacher : text.demoStudent),
                  AppAction(
                    variant: AppActionVariant.secondary,
                    icon: UiIconKind.swap,
                    onPressed: state.busy
                        ? null
                        : () => demo.enter(
                            organizer
                                ? AccountRole.student
                                : AccountRole.organizer,
                          ),
                    label: organizer
                        ? text.demoSwitchStudent
                        : text.demoSwitchTeacher,
                  ),
                ],
              ),
              const SizedBox(height: UiSpacing.sp2),
              UiText.body(text.demoInfo, color: colors.ink2),
              const SizedBox(height: UiSpacing.sp3),
              Wrap(
                spacing: UiSpacing.sp3,
                runSpacing: UiSpacing.sp2,
                children: [
                  _ExamCode(label: text.multipleChoice, code: numbersCode),
                  _ExamCode(label: text.demoWritten, code: tilesCode),
                ],
              ),
              const SizedBox(height: UiSpacing.sp3),
              Wrap(
                spacing: UiSpacing.sp2,
                runSpacing: UiSpacing.sp2,
                children: [
                  if (!organizer)
                    AppAction(
                      variant: AppActionVariant.primary,
                      onPressed: state.busy
                          ? null
                          : () {
                              final dashboard = context.read<DashboardCubit>();
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => ExamCodePage(
                                    onFinished: () {
                                      if (!dashboard.isClosed) dashboard.load();
                                    },
                                  ),
                                ),
                              );
                            },
                      label: text.enterExamCode,
                    ),
                  AppAction(
                    variant: AppActionVariant.danger,
                    onPressed: state.busy
                        ? null
                        : () async {
                            final confirmed = await showDialog<bool>(
                              context: context,
                              builder: (context) => AlertDialog(
                                scrollable: true,
                                title: Text(text.demoReset),
                                content: Text(text.demoConfirm),
                                actions: [
                                  AppAction(
                                    variant: AppActionVariant.quiet,
                                    onPressed: () =>
                                        Navigator.pop(context, false),
                                    label: text.cancel,
                                  ),
                                  AppAction(
                                    variant: AppActionVariant.primary,
                                    onPressed: () =>
                                        Navigator.pop(context, true),
                                    label: text.confirm,
                                  ),
                                ],
                              ),
                            );
                            if (confirmed == true && context.mounted) {
                              await demo.reset();
                            }
                          },
                    label: text.demoReset,
                  ),
                  AppAction(
                    variant: AppActionVariant.secondary,
                    onPressed: state.busy ? null : demo.exit,
                    label: text.demoExit,
                  ),
                ],
              ),
              if (state.status == DemoStatus.error) Text(text.demoError),
            ],
          ),
        );
      },
    );
  }
}

final class _ExamCode extends StatelessWidget {
  const _ExamCode({required this.label, required this.code});
  final String label;
  final String code;
  @override
  Widget build(BuildContext context) {
    final colors = UiTheme.of(context).colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.aiTint,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: UiSpacing.sp3,
          vertical: UiSpacing.sp2,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Flexible(child: UiText.small(label)),
            const SizedBox(width: UiSpacing.sp2),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                code,
                style: TextStyle(
                  color: colors.primary,
                  fontSize: UiTheme.of(context).typography.sm,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
