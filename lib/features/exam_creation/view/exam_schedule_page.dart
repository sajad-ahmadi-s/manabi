import 'package:manabi/features/exam_creation/widgets/authoring_header.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:manabi/features/exam_creation/widgets/authoring_summary.dart';
import 'package:manabi/features/exam_creation/logic/authoring.dart';
import 'package:manabi/app/widgets/app_action.dart';
import 'package:shamsi_date/shamsi_date.dart';
import 'package:ui_kit/ui_kit.dart';

import 'package:manabi/app/l10n/app_localizations.dart';
import 'package:manabi/app/widgets/app_back_button.dart';
import 'package:manabi/features/exam_creation/cubit/exam_creation_cubit.dart';
import 'package:manabi/features/exam_creation/widgets/jalali_calendar_delegate.dart';

final class ExamSchedulePage extends StatefulWidget {
  const ExamSchedulePage({super.key});

  @override
  State<ExamSchedulePage> createState() => _ExamSchedulePageState();
}

final class _ExamSchedulePageState extends State<ExamSchedulePage> {
  Jalali? _date;
  TimeOfDay? _time;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_date != null || _time != null) return;
    final opensAt = context.read<ExamCreationCubit>().state.opensAt.toLocal();
    _date = Jalali.fromDateTime(opensAt);
    _time = TimeOfDay.fromDateTime(opensAt);
  }

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final state = context.watch<ExamCreationCubit>().state;
    final date = _date!.toDateTime();
    final opens = DateTime(
      date.year,
      date.month,
      date.day,
      _time!.hour,
      _time!.minute,
    );
    final unchanged = state.opensAt.toLocal();
    final sameMinute =
        DateUtils.isSameDay(unchanged, opens) &&
        TimeOfDay.fromDateTime(unchanged) == _time;
    final closes = sameMinute
        ? state.closesAt
        : minimumClosing(opens, state.durationMinutes);
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: const AppBackButton(),
        title: Text(text.schedule),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              24,
              24,
              24,
              24 + MediaQuery.viewPaddingOf(context).bottom,
            ),
            children: [
              AuthoringHeader(section: text.scheduleTitle, position: 2),
              const SizedBox(height: 8),
              UiText.body(text.jalaliLocal),
              const SizedBox(height: 28),
              _ScheduleChoice(
                icon: UiIconKind.calendar,
                label: text.examDate,
                value: _date == null ? text.chooseDate : _dateLabel,
                onTap: _chooseDate,
              ),
              const SizedBox(height: 12),
              _ScheduleChoice(
                icon: UiIconKind.clock,
                label: text.examTime,
                value: _time == null ? text.chooseTime : _timeLabel,
                onTap: _chooseTime,
              ),
              const SizedBox(height: 28),
              UiSurface(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    UiText.h3(text.schedule),
                    UiText.body('${localExamDate(context, opens)} –'),
                    UiText.body(localExamDate(context, closes)),
                    UiText.small(opens.toLocal().timeZoneName),
                    if (!opens.isAfter(DateTime.now()))
                      Text(
                        text.futureSchedule,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: UiSpacing.sp4),
              AppAction(
                label: text.confirmSchedule,
                icon: UiIconKind.check,
                onPressed: !opens.isAfter(DateTime.now())
                    ? null
                    : () {
                        if (!sameMinute) {
                          context.read<ExamCreationCubit>().setSchedule(opens);
                        }
                        Navigator.of(context).pop();
                      },
              ),
            ],
          ),
        ),
      ),
    );
  }

  String get _dateLabel {
    final formatter = _date!.formatter;
    return '${formatter.dd} ${formatter.mN} ${formatter.yyyy}';
  }

  String get _timeLabel => _time!.format(context);

  Future<void> _chooseDate() async {
    final today = Jalali.now();
    final selected = await showDatePicker(
      context: context,
      calendarDelegate: const JalaliCalendarDelegate(),
      initialDate: (_date == null || _date! < today ? today : _date!)
          .toDateTime(),
      firstDate: today.toDateTime(),
      lastDate: Jalali(
        _date!.year > today.year + 2 ? _date!.year + 1 : today.year + 2,
        12,
        29,
      ).toDateTime(),
    );
    if (selected == null || !mounted) return;
    setState(() => _date = JalaliCalendarDelegate.toJalali(selected));
  }

  Future<void> _chooseTime() async {
    final selected = await showTimePicker(
      context: context,
      initialTime: _time ?? TimeOfDay.now(),
    );
    if (selected != null && mounted) setState(() => _time = selected);
  }
}

final class _ScheduleChoice extends StatelessWidget {
  const _ScheduleChoice({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final UiIconKind icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return UiPressable(
      onTap: onTap,
      variant: UiPressableVariant.surface,
      semanticLabel: label,
      child: UiSurface(
        variant: UiSurfaceVariant.row,
        child: ListTile(
          leading: UiIcon(kind: icon, size: 22),
          title: UiText.h3(label),
          subtitle: UiText.body(value),
          trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
        ),
      ),
    );
  }
}
