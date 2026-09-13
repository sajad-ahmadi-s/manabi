import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_jalali_date_picker/flutter_jalali_date_picker.dart';
import 'package:shamsi_date/shamsi_date.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/widgets/app_action.dart';
import '../../../app/widgets/app_back_button.dart';
import '../../../app/widgets/app_icon.dart';
import '../../../app/widgets/app_pressable.dart';
import '../../../app/widgets/app_surface.dart';
import '../cubit/exam_creation_cubit.dart';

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
            padding: const EdgeInsets.all(24),
            children: [
              Text(
                text.scheduleTitle,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(text.scheduleFullDescription),
              const SizedBox(height: 28),
              _ScheduleChoice(
                icon: AppIconKind.calendar,
                label: text.examDate,
                value: _date == null ? text.chooseDate : _dateLabel,
                onTap: _chooseDate,
              ),
              const SizedBox(height: 12),
              _ScheduleChoice(
                icon: AppIconKind.clock,
                label: text.examTime,
                value: _time == null ? text.chooseTime : _timeLabel,
                onTap: _chooseTime,
              ),
              const SizedBox(height: 28),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: AppAction(
                  label: text.confirmSchedule,
                  icon: Icons.check_rounded,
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

  final AppIconKind icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return AppPressable(
      onTap: onTap,
      variant: AppPressableVariant.surface,
      semanticLabel: label,
      child: AppSurface(
        padding: EdgeInsets.zero,
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: colors.secondaryContainer,
            child: AppIcon(kind: icon, color: colors.onSecondaryContainer),
          ),
          title: Text(label),
          subtitle: Text(value),
          trailing: const AppIcon(kind: AppIconKind.left),
        ),
      ),
    );
  }
}
