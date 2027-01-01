import 'package:material_ui/material_ui.dart';
import 'package:shamsi_date/shamsi_date.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:manabi/app/l10n/app_localizations.dart';
import 'package:manabi/features/exam_creation/cubit/exam_creation_cubit.dart';
import 'package:manabi/features/exam_creation/models/exam_creation_type.dart';

String localExamDate(BuildContext context, DateTime date) {
  final local = date.toLocal();
  final f = Jalali.fromDateTime(local).formatter;
  final time = MaterialLocalizations.of(
    context,
  ).formatTimeOfDay(TimeOfDay.fromDateTime(local), alwaysUse24HourFormat: true);
  return '\u2066${f.yyyy}/${f.mm}/${f.dd}  $time\u2069';
}

String examWindow(BuildContext context, DateTime opens, DateTime closes) =>
    '${localExamDate(context, opens)} – ${localExamDate(context, closes)} · ${opens.toLocal().timeZoneName}';

String contentSummary(AppLocalizations text, ExamCreationState state) {
  final pdf = state.bookletFileId == null
      ? text.bookletMissing
      : state.bookletName ?? text.bookletAttached;
  if (state.type == ExamCreationType.descriptive) return pdf;
  final count = state.answered;
  return '$pdf\n${text.answerKey} · ${count ?? "—"} / ${state.questionCount}';
}

String draftMessage(AppLocalizations text, String code) => switch (code) {
  'exam_quota_exceeded' => text.examQuotaExceeded,
  'exam_remote_failure' => text.networkUnavailable,
  'exam_unavailable' => text.examUnavailable,
  _ => text.invalidExamDraft,
};

final class AuthoringStep extends StatelessWidget {
  const AuthoringStep({
    required this.label,
    required this.summary,
    required this.icon,
    required this.onTap,
    super.key,
  });
  final String label;
  final String summary;
  final UiIconKind icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => UiPressable(
    onTap: onTap,
    variant: UiPressableVariant.surface,
    semanticLabel: label,
    child: UiSurface(
      padding: const EdgeInsets.all(UiSpacing.sp4),
      child: Row(
        children: [
          UiIcon(
            kind: icon,
            size: 22,
            color: UiTheme.of(context).colors.primary,
          ),
          const SizedBox(width: UiSpacing.sp3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                UiText.h3(label),
                const SizedBox(height: UiSpacing.sp1),
                UiText.small(summary, color: UiTheme.of(context).colors.ink2),
              ],
            ),
          ),
          const SizedBox(width: UiSpacing.sp2),
          Icon(
            Directionality.of(context) == TextDirection.rtl
                ? Icons.chevron_left
                : Icons.chevron_right,
            size: 20,
            color: UiTheme.of(context).colors.ink2,
          ),
        ],
      ),
    ),
  );
}
