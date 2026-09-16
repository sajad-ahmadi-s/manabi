import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_jalali_date_picker/flutter_jalali_date_picker.dart';
import 'package:shamsi_date/shamsi_date.dart';
import 'package:ui_kit/ui_kit.dart';

import 'package:azmoon_saz/app/l10n/app_localizations.dart';
import 'package:azmoon_saz/app/widgets/app_back_button.dart';
import 'package:azmoon_saz/features/exam_creation/cubit/exam_creation_cubit.dart';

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
              UiText.h1(text.scheduleTitle),
              const SizedBox(height: 8),
              UiText.body(text.scheduleFullDescription),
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
              UiAction.primary(
                label: text.confirmSchedule,
                leadingIcon: UiIconKind.check,
                onPressed: _date == null || _time == null
                    ? null
                    : () {
                        final date = _date!.toDateTime();
                        context.read<ExamCreationCubit>().setSchedule(
                          DateTime(
                            date.year,
                            date.month,
                            date.day,
                            _time!.hour,
                            _time!.minute,
                          ),
                        );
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
    final selected = await showJalaliDatePicker(
      context,
      initialDate: _date ?? Jalali.fromDateTime(DateTime.now()),
      firstDate: Jalali.now(),
      lastDate: Jalali(Jalali.now().year + 2, 12, 29),
      popOnSelectDate: false,
    );
    if (selected != null) setState(() => _date = selected);
  }

  Future<void> _chooseTime() async {
    final selected = await showTimePicker(
      context: context,
      initialTime: _time ?? TimeOfDay.now(),
    );
    if (selected != null) setState(() => _time = selected);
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
          trailing: const UiIcon(kind: UiIconKind.left),
        ),
      ),
    );
  }
}
